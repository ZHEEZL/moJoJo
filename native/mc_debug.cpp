// Source debugging for locally built Mojo executables on Windows x64.
// Only the worker thread owns the engine. The UI exchanges immutable snapshots.
#include "mc_internal.h"
#include <dbghelp.h>
#include <dbgeng.h>
#include <wrl/client.h>
#include <condition_variable>
#include <mutex>
#include <sstream>
#include <thread>
#include <vector>
#include <algorithm>
#include <string>

MC_API int mc_fs_same_path(const char*, int, const char*, int);

namespace {
using Microsoft::WRL::ComPtr;
enum Command { Resume=1, Over, Into, Out, SelectFrame, Stop };
struct Session {
    std::mutex lock;
    std::condition_variable wake;
    bool busy=false;
    int command=0, frame=0;
    std::string snapshot, output;
    std::wstring pending;
    bool changed=false;
    bool changes() {
        std::lock_guard<std::mutex> guard(lock);
        return changed;
    }
    bool takeChanges(std::wstring& points) {
        std::lock_guard<std::mutex> guard(lock);
        if(!changed) return false;
        points=std::move(pending);
        changed=false;
        return true;
    }
    void drain(HANDLE pipe) {
        char buf[32768];
        for(int i=0; i<8; ++i) {
            DWORD available=0, n=0;
            if(!PeekNamedPipe(pipe,nullptr,0,nullptr,&available,nullptr) || !available) break;
            if(!ReadFile(pipe,buf,std::min<DWORD>(available,sizeof(buf)),&n,nullptr) || !n) break;
            std::lock_guard<std::mutex> guard(lock);
            output.append(buf,n);
            if(output.size()>262144) output.erase(0,output.size()-196608);
        }
    }
    void publish(std::string text) {
        std::lock_guard<std::mutex> guard(lock);
        snapshot = std::move(text);
    }
    bool cancelled() {
        std::lock_guard<std::mutex> guard(lock);
        return command == Stop;
    }
    int wait(int& index) {
        std::unique_lock<std::mutex> guard(lock);
        wake.wait(guard, [this]{ return command != 0; });
        int request=command;
        index=frame;
        if (command != Stop) command=0;
        return request;
    }
};
// Explicit join before unloading the DLL. No COM or thread teardown under loader lock.
Session session;
std::thread* worker=nullptr;

std::string field(const wchar_t* value) {
    std::string text=mc_wide_to_utf8(value);
    for (char& c : text) if(c=='\t' || c=='\n' || c=='\r') c=' ';
    return text;
}

struct Engine {
    DebugChild child;
    ComPtr<IDebugClient5> client;
    ComPtr<IDebugControl4> control;
    ComPtr<IDebugSymbols3> symbols;
    bool launched=false;
    ~Engine() { if (launched) client->EndSession(DEBUG_END_ACTIVE_TERMINATE); }
    static std::string failure(const char* op, HRESULT hr) {
        char buf[32]{};
        sprintf_s(buf, " (0x%08lX)", (unsigned long)hr);
        return std::string("E\t")+op+buf;
    }
    void locals(std::string& text) {
        ComPtr<IDebugSymbolGroup2> vars;
        if(symbols->GetScopeSymbolGroup2(DEBUG_SCOPE_GROUP_LOCALS,nullptr,&vars)!=S_OK) return;
        ULONG count=0;
        vars->GetNumberSymbols(&count);
        for(ULONG i=0; i<count && i<256 && text.size()<196608; ++i) {
            wchar_t n[256]{},t[256]{},v[512]{};
            if(FAILED(vars->GetSymbolNameWide(i,n,256,nullptr))) continue;
            vars->GetSymbolTypeNameWide(i,t,256,nullptr);
            std::string type=field(t);
            // The Windows Mojo compiler wraps scalar values in a one-element array.
            // Ask the debugger for the typed child instead of displaying the wrapper.
            if(type.rfind("!kgen.scalar<",0)==0 && type.back()=='>') {
                ULONG expanded=0;
                if(vars->ExpandSymbol(i,TRUE)==S_OK && vars->GetNumberSymbols(&expanded)==S_OK && expanded==count+1) {
                    count=expanded;
                    ++i;
                    type=type.substr(13,type.size()-14);
                    if(type=="index") type="Int";
                    else if(type=="i1") type="Bool";
                    else if(type.rfind("si",0)==0) type="Int"+type.substr(2);
                    else if(type.rfind("ui",0)==0) type="UInt"+type.substr(2);
                    else if(type.rfind("f",0)==0) type="Float"+type.substr(1);
                }
            }
            vars->GetSymbolValueTextWide(i,v,512,nullptr);
            auto val=field(v);
            if(val.rfind("0n",0)==0) val.erase(0,2);
            if(val.empty() || val=="<Internal implementation error>") val="?";
            text+="V\t"+field(n)+"\t"+type+"\t"+val+"\n";
        }
    }
    std::string paused(int index) {
        DEBUG_STACK_FRAME frames[64]{};
        ULONG count=0;
        auto hr=control->GetStackTrace(0,0,0,frames,64,&count);
        if(FAILED(hr) || !count) return failure("GetStackTrace",hr);
        if(index<0 || index>=(int)count) index=0;
        hr=symbols->SetScopeFrameByIndex(index);
        if(FAILED(hr)) return failure("Select frame",hr);
        std::string text="P\t"+std::to_string(index)+"\n";
        for(ULONG i=0; i<count; ++i) {
            wchar_t name[512]{},path[1024]{};
            ULONG line=0;
            auto ip=frames[i].InstructionOffset;
            symbols->GetNameByOffsetWide(ip,name,512,nullptr,nullptr);
            symbols->GetLineByOffsetWide(ip,&line,path,1024,nullptr,nullptr);
            auto title=field(name);
            auto sep=title.find('!');
            if(sep!=std::string::npos) title.erase(0,sep+1);
            text+="F\t"+std::to_string(line)+"\t"+(title.empty()?"?":title)+"\t"+field(path)+"\n";
        }
        locals(text);
        return text;
    }
    // DbgEng owns breakpoints and invalidates them immediately on removal.
    std::unordered_map<ULONG64,IDebugBreakpoint*> installed;
    HRESULT bind(const std::wstring& points) {
        std::wistringstream input(points);
        std::wstring row;
        std::unordered_map<ULONG64,bool> desired;
        while(std::getline(input,row)) {
            auto sep=row.find(L'\t');
            auto requested=wcstoul(row.c_str(),nullptr,10);
            if(sep==std::wstring::npos || !requested) continue;
            auto file=row.substr(sep+1);
            ULONG64 ip=0;
            if(symbols->GetOffsetByLineWide(requested,file.c_str(),&ip)!=S_OK) continue;
            ULONG actual=0;
            wchar_t path[1024]{};
            if(symbols->GetLineByOffsetWide(ip,&actual,path,1024,nullptr,nullptr)!=S_OK || actual!=requested) continue;
            // DbgEng also accepts a basename match from a different directory.
            auto wanted=mc_wide_to_utf8(file.c_str());
            auto found=mc_wide_to_utf8(path);
            if(!mc_fs_same_path(wanted.data(),(int)wanted.size(),found.data(),(int)found.size())) continue;
            desired[ip]=true;
            if(installed.count(ip)) continue;
            IDebugBreakpoint* bp=nullptr;
            HRESULT hr=control->AddBreakpoint(DEBUG_BREAKPOINT_CODE,DEBUG_ANY_ID,&bp);
            if(hr!=S_OK) return hr;
            if((hr=bp->SetOffset(ip))!=S_OK || (hr=bp->AddFlags(DEBUG_BREAKPOINT_ENABLED))!=S_OK) return hr;
            installed.emplace(ip,bp);
        }
        for(auto it=installed.begin();it!=installed.end();) {
            if(desired.count(it->first)) { ++it; continue; }
            HRESULT hr=control->RemoveBreakpoint(it->second);
            if(hr!=S_OK) return hr;
            it=installed.erase(it);
        }
        return S_OK;
    }
    HRESULT applyChanges() {
        std::wstring points;
        return session.takeChanges(points) ? bind(points) : S_OK;
    }
    std::string run(const std::wstring& exe, const std::wstring& cwd, const std::wstring& points) {
        auto slash=exe.find_last_of(L"\\/");
        auto dir=exe.substr(0,slash);
        auto image=exe.substr(slash+1);
        if(image!=L"mojojo_debug.exe" || slash==std::wstring::npos) return "E\tInvalid debug target";
#define CHECK_DEBUG(call) do { auto code=(call); if(code!=S_OK) return failure(#call,code); } while(0)
        CHECK_DEBUG(DebugCreate(__uuidof(IDebugClient5), &client));
        CHECK_DEBUG(client.As(&control));
        CHECK_DEBUG(client.As(&symbols));
        CHECK_DEBUG(symbols->SetSymbolPathWide(dir.c_str()));
        CHECK_DEBUG(symbols->AddSymbolOptions(SYMOPT_LOAD_LINES | SYMOPT_NO_PROMPTS));
        CHECK_DEBUG(control->AddEngineOptions(DEBUG_ENGOPT_INITIAL_BREAK));
        if(!child.launch(exe,cwd)) return "E\tCould not start debug program";
        CHECK_DEBUG(client->AttachProcess(0,GetProcessId(child.process),DEBUG_ATTACH_DEFAULT));
        launched=true;
        bool initial=true, loader=true, rebind=false, stepping=false;
        for(;;) {
            if(session.cancelled()) return "S";
            auto hr=control->WaitForEvent(0,25);
            session.drain(child.output);
            if(hr==S_FALSE || hr==HRESULT_FROM_WIN32(ERROR_TIMEOUT)) {
                if(!initial && !stepping && !rebind && session.changes()) {
                    // Synchronize changes on the engine thread at a debug event.
                    if(!DebugBreakProcess(child.process)) continue;
                    rebind=true;
                }
                continue;
            }
            ULONG status=0;
            control->GetExecutionStatus(&status);
            if(status==DEBUG_STATUS_NO_DEBUGGEE) {
                ULONG code=0;
                GetExitCodeProcess(child.process,&code);
                return "D\t"+std::to_string(code);
            }
            if(hr!=S_OK) return failure("WaitForEvent",hr);
            if(initial) {
                initial=false;
                CHECK_DEBUG(symbols->ReloadWide(L"/f mojojo_debug.exe"));
                CHECK_DEBUG(bind(points));
                if(installed.empty() && !points.empty()) return "B";
                CHECK_DEBUG(control->SetCodeLevel(DEBUG_LEVEL_SOURCE));
                if(ResumeThread(child.thread)==DWORD(-1)) return failure("Resume",HRESULT_FROM_WIN32(GetLastError()));
                CHECK_DEBUG(control->SetExecutionStatus(DEBUG_STATUS_GO));
                session.publish("R");
                continue;
            }
            if(status!=DEBUG_STATUS_BREAK) continue;
            ULONG type=0, pid=0, tid=0;
            DEBUG_LAST_EVENT_INFO_EXCEPTION info{};
            control->GetLastEventInformation(&type,&pid,&tid,&info,sizeof(info),nullptr,nullptr,0,nullptr);
            bool internal=(loader || rebind) && type==DEBUG_EVENT_EXCEPTION && info.FirstChance
                && info.ExceptionRecord.ExceptionCode==EXCEPTION_BREAKPOINT;
            loader=false;
            if(internal) {
                rebind=false;
                CHECK_DEBUG(applyChanges());
                CHECK_DEBUG(control->SetExecutionStatus(DEBUG_STATUS_GO));
                continue;
            }
            int index=0;
            // Only the original user breakpoint event should evaluate conditions.
            // Steps, faults and viewing a different frame must always remain paused.
            bool hit=!stepping && type==DEBUG_EVENT_BREAKPOINT;
            for(;;) {
                auto text=paused(index);
                if(text[0]=='E') return text;
                if(hit) text+="H\n";
                hit=false;
                session.publish(std::move(text));
                auto request=session.wait(index);
                if(request==Stop) return "S";
                if(request==SelectFrame) continue;
                CHECK_DEBUG(symbols->SetScopeFrameByIndex(0));
                CHECK_DEBUG(applyChanges());
                stepping=request!=Resume;
                if(request==Out) {
                    CHECK_DEBUG(control->Execute(DEBUG_OUTCTL_IGNORE,"gu",DEBUG_EXECUTE_NOT_LOGGED));
                } else {
                    ULONG mode=request==Over ? DEBUG_STATUS_STEP_OVER : request==Into ? DEBUG_STATUS_STEP_INTO : DEBUG_STATUS_GO;
                    CHECK_DEBUG(control->SetExecutionStatus(mode));
                }
                session.publish("R");
                break;
            }
        }
#undef CHECK_DEBUG
    }
};
}

MC_API int mc_debug_start(const char* data,int size) {
    if(!data || size<=0) return 0;
    auto spec=mc_utf8_to_wide(data,size);
    auto first=spec.find(L'\n'), second=spec.find(L'\n',first+1);
    if(first==std::wstring::npos || second==std::wstring::npos) return 0;
    {
        std::lock_guard<std::mutex> guard(session.lock);
        if(session.busy) return 0;
        session.busy=true;
        session.command=0;
        session.snapshot.clear();
        session.output.clear();
        session.changed=false;
        session.pending.clear();
    }
    if(worker) { worker->join(); delete worker; worker=nullptr; }
    try {
        worker=new std::thread([spec,first,second]{
            std::string result;
            try { result=Engine().run(spec.substr(0,first),spec.substr(first+1,second-first-1),spec.substr(second+1)); }
            catch(...) { result="E\tDebugger worker failed"; }
            std::lock_guard<std::mutex> guard(session.lock);
            session.snapshot=std::move(result);
            session.busy=false;
        });
    } catch(...) {
        std::lock_guard<std::mutex> guard(session.lock);
        session.busy=false;
        return 0;
    }
    return 1;
}

MC_API void mc_debug_points(const char* data,int size) {
    std::lock_guard<std::mutex> guard(session.lock);
    if(!session.busy) return;
    session.pending=size>0 ? mc_utf8_to_wide(data,size) : std::wstring();
    session.changed=true;
}

MC_API void mc_debug_command(int command,int frame) {
    std::lock_guard<std::mutex> guard(session.lock);
    if(!session.busy || session.command==Stop || command<Resume || command>Stop) return;
    session.command=command;
    session.frame=frame;
    session.wake.notify_one();
}

MC_API int mc_debug_output(char* out,int cap) {
    std::lock_guard<std::mutex> guard(session.lock);
    if(!out || session.output.empty() || (size_t)cap<session.output.size()) return 0;
    auto n=(int)session.output.size();
    memcpy(out,session.output.data(),n);
    session.output.clear();
    return n;
}

MC_API int mc_debug_poll(char* out,int cap) {
    std::lock_guard<std::mutex> guard(session.lock);
    if(!out || session.snapshot.empty() || (size_t)cap<session.snapshot.size()) return 0;
    int n=(int)session.snapshot.size();
    memcpy(out,session.snapshot.data(),n);
    session.snapshot.clear();
    return n;
}

MC_API void mc_debug_close() {
    mc_debug_command(Stop,0);
    if(worker) { worker->join(); delete worker; worker=nullptr; }
}

// Only a directory created by this IDE session can be cleaned.
static std::wstring debugFolder;
MC_API int mc_debug_mkdir(const char* dir,int size) {
    auto folder=mc_utf8_to_wide(dir,size);
    if(!CreateDirectoryW(folder.c_str(),nullptr)) return 0;
    debugFolder=folder;
    return 1;
}

MC_API int mc_debug_cleanup(const char* dir,int size) {
    auto folder=mc_utf8_to_wide(dir,size);
    if(folder.empty() || folder!=debugFolder) return 0;
    debugFolder.clear();
    auto attr=GetFileAttributesW(folder.c_str());
    if(attr==INVALID_FILE_ATTRIBUTES || (attr&FILE_ATTRIBUTE_REPARSE_POINT)) return 0;
    for(auto file : {L"mojojo_debug.exe", L"mojojo_debug.pdb", L"mojojo_debug.ilk",
                     L"Compilation.dll", L"CompilerRT.dll", L"Globals.dll", L"LLVMSupport.dll", L"RuntimeGlobals.dll"}) {
        auto item=folder+L"\\"+file;
        auto flags=GetFileAttributesW(item.c_str());
        if(flags==INVALID_FILE_ATTRIBUTES || (flags&(FILE_ATTRIBUTE_REPARSE_POINT|FILE_ATTRIBUTE_DIRECTORY))) continue;
        if(flags&FILE_ATTRIBUTE_READONLY) SetFileAttributesW(item.c_str(),flags&~FILE_ATTRIBUTE_READONLY);
        for(int i=0;i<6 && !DeleteFileW(item.c_str()) && GetLastError()==ERROR_SHARING_VIOLATION;++i) Sleep(10);
    }
    return RemoveDirectoryW(folder.c_str()) ? 1 : 0;
}
