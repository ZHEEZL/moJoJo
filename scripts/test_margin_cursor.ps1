param([Parameter(Mandatory=$true)][int]$ProcessId, [switch]$Apply)
$ErrorActionPreference='Stop'
Add-Type @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class MarginCursor {
    public delegate bool Callback(IntPtr h, IntPtr data);
    [DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr h, Callback cb, IntPtr data);
    [DllImport("user32.dll",CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr h,StringBuilder name,int size);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h,out uint pid);
    [DllImport("user32.dll")] static extern IntPtr SendMessageW(IntPtr h,uint m,IntPtr wp,IntPtr lp);
    public static string Check(IntPtr parent, uint pid, bool apply) {
        int checkedMargins=0,changed=0,errors=0;
        EnumChildWindows(parent, (h,data) => {
            uint owner;
            GetWindowThreadProcessId(h,out owner);
            var name=new StringBuilder(64);
            GetClassName(h,name,64);
            if (owner!=pid || name.ToString()!="Scintilla") return true;
            for(int m=0;m<5;m++){
                if ((int)SendMessageW(h,2243,(IntPtr)m,IntPtr.Zero)<=0) continue;
                ++checkedMargins;
                if ((int)SendMessageW(h,2249,(IntPtr)m,IntPtr.Zero)!=2 && apply) {
                    SendMessageW(h,2248,(IntPtr)m,(IntPtr)2);
                    ++changed;
                }
                if ((int)SendMessageW(h,2249,(IntPtr)m,IntPtr.Zero)!=2) ++errors;
            }
            return true;
        },IntPtr.Zero);
        if(checkedMargins<5 || errors>0) throw new Exception("Checked "+checkedMargins+" margins, incorrect cursors: "+errors);
        return "Arrow confirmed on "+checkedMargins+" editor margins, changed "+changed;
    }
}
'@
$app=Get-Process -Id $ProcessId
if ($app.ProcessName -ne 'moJoJo' -or -not $app.MainWindowHandle) {throw "Expected a running moJoJo editor"}
[MarginCursor]::Check($app.MainWindowHandle,$app.Id,$Apply.IsPresent)
