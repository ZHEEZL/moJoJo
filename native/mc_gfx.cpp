// moJoJo native host layer - frameless Win32 window, events, Direct2D/DirectWrite replay, popups.
#include "mc_internal.h"
#include <set>

McState g;

// ---------------------------------------------------------------------------
// UTF-8 / UTF-16 helpers
// ---------------------------------------------------------------------------
std::wstring mc_utf8_to_wide(const char* s, int len) {
    if (!s) return L"";
    if (len < 0) len = (int)strlen(s);
    if (len == 0) return L"";
    int n = MultiByteToWideChar(CP_UTF8, 0, s, len, nullptr, 0);
    if (n <= 0) return L"";
    std::wstring w;
    w.resize((size_t)n);
    MultiByteToWideChar(CP_UTF8, 0, s, len, w.data(), n);
    return w;
}

std::string mc_wide_to_utf8(const wchar_t* s, int len) {
    if (!s) return "";
    if (len < 0) len = (int)wcslen(s);
    if (len == 0) return "";
    int n = WideCharToMultiByte(CP_UTF8, 0, s, len, nullptr, 0, nullptr, nullptr);
    if (n <= 0) return "";
    std::string out;
    out.resize((size_t)n);
    WideCharToMultiByte(CP_UTF8, 0, s, len, out.data(), n, nullptr, nullptr);
    return out;
}

// ---------------------------------------------------------------------------
// Events
// ---------------------------------------------------------------------------
void mc_push_event(int type, int x, int y, int a, int b, int c, int d, int surface) {
    int next = (g.evHead + 1) % MC_EVENT_MAX;
    if (next == g.evTail) return;
    McEvent& e = g.events[g.evHead];
    e.type = type;
    e.x = x;
    e.y = y;
    e.a = a;
    e.b = b;
    e.c = c;
    e.d = d;
    e.surface = surface;
    if (type == EV_SCI && a != 2028) {
        HWND source = (g.sci2 && GetFocus() == g.sci2) ? g.sci2 : g.sci;
        if (source) e.surface = -GetDlgCtrlID(source);
    }
    g.evHead = next;
}

static void mc_track_mods(int vk, bool down) {
    int bit = 0;
    if (vk == VK_SHIFT || vk == VK_LSHIFT || vk == VK_RSHIFT) bit = MC_MOD_SHIFT;
    else if (vk == VK_CONTROL || vk == VK_LCONTROL || vk == VK_RCONTROL) bit = MC_MOD_CTRL;
    else if (vk == VK_MENU || vk == VK_LMENU || vk == VK_RMENU) bit = MC_MOD_ALT;
    if (!bit) return;
    if (down) g.mods |= bit; else g.mods &= ~bit;
}

int mc_mods_key() {
    int m = g.mods;
    if (GetKeyState(VK_SHIFT) & 0x8000) m |= MC_MOD_SHIFT;
    if (GetKeyState(VK_CONTROL) & 0x8000) m |= MC_MOD_CTRL;
    if (GetKeyState(VK_MENU) & 0x8000) m |= MC_MOD_ALT;
    return m;
}

int mc_mods_mouse(WPARAM wParam) {
    int m = 0;
    if (wParam & MK_SHIFT) m |= MC_MOD_SHIFT;
    if (wParam & MK_CONTROL) m |= MC_MOD_CTRL;
    if (GetKeyState(VK_MENU) & 0x8000) m |= MC_MOD_ALT;
    return m;
}

int mc_logical(int px) {
    if (g.scale <= 0.0f) return px;
    return (int)lroundf((float)px / g.scale);
}

HWND mc_main_hwnd() { return g.hwnd; }
HWND mc_active_hwnd() {
    if (g.welcome && g.welcomeVisible) return g.welcome;
    return g.hwnd;
}

// Updated on the UI thread when the user applies a keyboard profile.
static bool g_shortcuts[2048] = {};

MC_API void mc_keymap_set(int code) {
    if (!code) {
        for (auto& enabled : g_shortcuts) enabled = false;
    } else if (code > 0 && code < 2048) {
        g_shortcuts[code] = true;
    }
}

bool mc_is_global_shortcut(int vk, int mods) {
    return vk > 0 && vk < 256 && mods >= 0 && mods < 8 && g_shortcuts[mods * 256 + vk];
}

// ---------------------------------------------------------------------------
// Cursor
// ---------------------------------------------------------------------------
static HCURSOR cursor_for(int t) {
    switch (t) {
        case 1: return LoadCursorW(nullptr, IDC_HAND);
        case 2: return LoadCursorW(nullptr, IDC_IBEAM);
        case 3: return LoadCursorW(nullptr, IDC_SIZEWE);
        case 4: return LoadCursorW(nullptr, IDC_SIZENWSE);
        case 5: return LoadCursorW(nullptr, IDC_SIZENS);
        case 6: return LoadCursorW(nullptr, IDC_CROSS);
        default: return LoadCursorW(nullptr, IDC_ARROW);
    }
}

static void apply_cursor_if_owned(int type) {
    HWND cap = GetCapture();
    if (cap == g.popup || cap == g.hwnd || cap == g.welcome) {
        SetCursor(cursor_for(type));
        return;
    }
    POINT pt{};
    if (!GetCursorPos(&pt)) return;
    HWND under = WindowFromPoint(pt);
    if (under == g.popup) {
        SetCursor(cursor_for(type));
    } else if (under == g.hwnd || under == g.welcome) {
        LRESULT ht = SendMessageW(under, WM_NCHITTEST, 0, MAKELPARAM(pt.x, pt.y));
        if (ht == HTCLIENT) SetCursor(cursor_for(type));
    }
}

static void refresh_cursor_under_mouse() {
    POINT pt{};
    if (!GetCursorPos(&pt)) return;
    HWND under = WindowFromPoint(pt);
    if (!under) return;
    LRESULT ht = SendMessageW(under, WM_NCHITTEST, 0, MAKELPARAM(pt.x, pt.y));
    SendMessageW(under, WM_SETCURSOR, (WPARAM)under, MAKELPARAM((WORD)ht, WM_MOUSEMOVE));
}

// ---------------------------------------------------------------------------
// DirectWrite helpers
// ---------------------------------------------------------------------------
static std::wstring gfx_module_dir() {
    wchar_t buf[MAX_PATH]{};
    GetModuleFileNameW(g.hinst, buf, MAX_PATH);
    std::wstring s(buf);
    size_t pos = s.find_last_of(L"\\/");
    return pos == std::wstring::npos ? L"." : s.substr(0, pos);
}

static void load_bundled_fonts() {
    std::wstring dirs[3] = {
        gfx_module_dir() + L"\\fonts",
        gfx_module_dir() + L"\\assets\\fonts",
        L"assets\\fonts"
    };
    std::vector<std::wstring> files;
    for (const auto& d : dirs) {
        WIN32_FIND_DATAW fd{};
        HANDLE h = FindFirstFileW((d + L"\\*.ttf").c_str(), &fd);
        if (h == INVALID_HANDLE_VALUE) continue;
        do {
            if (!(fd.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY)) {
                files.push_back(d + L"\\" + fd.cFileName);
            }
        } while (FindNextFileW(h, &fd));
        FindClose(h);
        if (!files.empty()) break;
    }
    if (files.empty()) return;

    // 1) Register privately for GDI / Scintilla editor rendering
    for (const auto& f : files) {
        AddFontResourceExW(f.c_str(), FR_PRIVATE, 0);
    }

    // 2) Register privately for DirectWrite / Direct2D UI rendering
    Microsoft::WRL::ComPtr<IDWriteFactory5> dw5;
    if (g.dw && SUCCEEDED(g.dw.As(&dw5)) && dw5) {
        Microsoft::WRL::ComPtr<IDWriteFontSetBuilder1> builder;
        if (SUCCEEDED(dw5->CreateFontSetBuilder(&builder)) && builder) {
            bool added = false;
            for (const auto& f : files) {
                Microsoft::WRL::ComPtr<IDWriteFontFile> ff;
                if (SUCCEEDED(dw5->CreateFontFileReference(f.c_str(), nullptr, &ff)) && ff) {
                    if (SUCCEEDED(builder->AddFontFile(ff.Get()))) added = true;
                }
            }
            if (added) {
                Microsoft::WRL::ComPtr<IDWriteFontSet> fset;
                if (SUCCEEDED(builder->CreateFontSet(&fset)) && fset) {
                    dw5->CreateFontCollectionFromFontSet(fset.Get(), &g.privateFonts);
                }
            }
        }
    }
}

static bool family_in_collection(IDWriteFontCollection* coll, const wchar_t* name) {
    if (!coll) return false;
    UINT32 idx = 0;
    BOOL exists = FALSE;
    coll->FindFamilyName(name, &idx, &exists);
    return exists != FALSE;
}

static bool family_exists(const wchar_t* name) {
    if (!g.dw) return false;
    if (g.privateFonts && family_in_collection(g.privateFonts.Get(), name)) return true;
    Microsoft::WRL::ComPtr<IDWriteFontCollection> coll;
    if (FAILED(g.dw->GetSystemFontCollection(&coll, FALSE))) return false;
    return family_in_collection(coll.Get(), name);
}

static void choose_families() {
    const wchar_t* ui[] = {L"Inter", L"Segoe UI Variable Text", L"Segoe UI", L"Tahoma"};
    for (auto* n : ui) {
        if (family_exists(n)) { wcscpy_s(g.uiFamily, n); break; }
    }
    const wchar_t* mono[] = {L"JetBrains Mono", L"Cascadia Code", L"Cascadia Mono", L"Consolas", L"Courier New"};
    for (auto* n : mono) {
        if (family_exists(n)) { wcscpy_s(g.monoFamily, n); break; }
    }
}

struct FmtEntry {
    int fam;
    float size;
    int weight;
    Microsoft::WRL::ComPtr<IDWriteTextFormat> fmt;
};
static FmtEntry g_fmts[128];
static int g_fmtCount = 0;
static std::wstring previewFamily;

MC_API int mc_font_names(char* out, int cap) {
    if (!out || cap <= 0 || !g.dw) return 0;
    std::set<std::wstring> names;
    auto collect = [&](IDWriteFontCollection* collection) {
        if (!collection) return;
        for (UINT32 i = 0; i < collection->GetFontFamilyCount(); ++i) {
            Microsoft::WRL::ComPtr<IDWriteFontFamily> family;
            Microsoft::WRL::ComPtr<IDWriteLocalizedStrings> labels;
            if (FAILED(collection->GetFontFamily(i, &family)) ||
                FAILED(family->GetFamilyNames(&labels))) continue;
            UINT32 index = 0;
            BOOL exists = FALSE;
            labels->FindLocaleName(L"en-us", &index, &exists);
            wchar_t name[256]{};
            if (SUCCEEDED(labels->GetString(exists ? index : 0, name, 256)) && name[0])
                names.emplace(name);
        }
    };
    Microsoft::WRL::ComPtr<IDWriteFontCollection> system;
    g.dw->GetSystemFontCollection(&system, FALSE);
    collect(g.privateFonts.Get());
    collect(system.Get());
    int used = 0;
    auto append = [&](const std::wstring& name) {
        auto utf8 = mc_wide_to_utf8(name.c_str(), static_cast<int>(name.size()));
        if (used + utf8.size() + 2 > static_cast<size_t>(cap)) return;
        if (used) out[used++] = '\n';
        memcpy(out + used, utf8.data(), utf8.size());
        used += static_cast<int>(utf8.size());
    };
    for (auto name : {L"JetBrains Mono", L"Consolas", L"Cascadia Code", L"Cascadia Mono",
                      L"Fira Code", L"Source Code Pro", L"Lucida Console", L"Courier New"})
        if (names.erase(name)) append(name);
    for (const auto& name : names) append(name);
    out[used] = 0;
    return used;
}

static IDWriteTextFormat* get_format(int fam, float size, int weight) {
    for (int i = 0; i < g_fmtCount; i++) {
        if (g_fmts[i].fam == fam && g_fmts[i].weight == weight && fabsf(g_fmts[i].size - size) < 0.01f)
            return g_fmts[i].fmt.Get();
    }
    if (g_fmtCount >= 128) g_fmtCount = 0;
    const wchar_t* fname = (fam == 2 && !previewFamily.empty())
                               ? previewFamily.c_str()
                               : (fam == 1 || fam == 2 ? g.monoFamily : g.uiFamily);
    IDWriteFontCollection* coll = nullptr;
    if (g.privateFonts && family_in_collection(g.privateFonts.Get(), fname)) {
        coll = g.privateFonts.Get();
    }
    Microsoft::WRL::ComPtr<IDWriteTextFormat> fmt;
    HRESULT hr = g.dw->CreateTextFormat(fname, coll,
        (DWRITE_FONT_WEIGHT)weight, DWRITE_FONT_STYLE_NORMAL, DWRITE_FONT_STRETCH_NORMAL,
        size, L"en-us", &fmt);
    if (FAILED(hr) || !fmt) return nullptr;
    fmt->SetWordWrapping(DWRITE_WORD_WRAPPING_NO_WRAP);
    fmt->SetTextAlignment(DWRITE_TEXT_ALIGNMENT_LEADING);
    fmt->SetParagraphAlignment(DWRITE_PARAGRAPH_ALIGNMENT_NEAR);
    g_fmts[g_fmtCount].fam = fam;
    g_fmts[g_fmtCount].size = size;
    g_fmts[g_fmtCount].weight = weight;
    g_fmts[g_fmtCount].fmt = fmt;
    g_fmtCount++;
    return g_fmts[g_fmtCount - 1].fmt.Get();
}

static std::unordered_map<uint64_t, float> g_widthCache;

MC_API void mc_preview_font(const char* name, int len) {
    auto next = mc_utf8_to_wide(name, len);
    if (previewFamily == next) return;
    previewFamily = std::move(next);
    g_fmtCount = 0;
    g_widthCache.clear();
}

// ---------------------------------------------------------------------------
// Cached SVG path -> ID2D1PathGeometry (in 0..16 viewBox coordinates)
// ---------------------------------------------------------------------------
static std::unordered_map<std::string, Microsoft::WRL::ComPtr<ID2D1PathGeometry>> g_svgCache;

static void svg_skip_sep(const char* s, int len, int& p) {
    while (p < len && (s[p] == ' ' || s[p] == '\t' || s[p] == '\r' || s[p] == '\n' || s[p] == ',')) p++;
}

static bool svg_has_num(const char* s, int len, int p) {
    svg_skip_sep(s, len, p);
    if (p >= len) return false;
    char ch = s[p];
    return (ch >= '0' && ch <= '9') || ch == '-' || ch == '+' || ch == '.';
}

static bool svg_read_float(const char* s, int len, int& p, float& out) {
    svg_skip_sep(s, len, p);
    if (p >= len) return false;
    int start = p;
    if (s[p] == '+' || s[p] == '-') p++;
    bool hasDig = false;
    while (p < len && s[p] >= '0' && s[p] <= '9') { hasDig = true; p++; }
    if (p < len && s[p] == '.') {
        p++;
        while (p < len && s[p] >= '0' && s[p] <= '9') { hasDig = true; p++; }
    }
    if (!hasDig) { p = start; return false; }
    if (p < len && (s[p] == 'e' || s[p] == 'E')) {
        int ep = p + 1;
        if (ep < len && (s[ep] == '+' || s[ep] == '-')) ep++;
        int ed = ep;
        while (ep < len && s[ep] >= '0' && s[ep] <= '9') ep++;
        if (ep > ed) p = ep;
    }
    char buf[64];
    int n = p - start;
    if (n >= 63) n = 63;
    memcpy(buf, s + start, (size_t)n);
    buf[n] = 0;
    out = (float)strtod(buf, nullptr);
    return true;
}

static bool svg_read_flag(const char* s, int len, int& p, int& out) {
    svg_skip_sep(s, len, p);
    if (p >= len || (s[p] != '0' && s[p] != '1')) return false;
    out = s[p++] - '0';
    return true;
}

static ID2D1PathGeometry* get_svg_geometry(const char* d, int len, bool evenodd) {
    if (!d || len <= 0 || !g.d2d) return nullptr;
    std::string key;
    key.reserve((size_t)len + 2);
    key.push_back(evenodd ? 'E' : 'W');
    key.push_back(':');
    key.append(d, (size_t)len);
    auto it = g_svgCache.find(key);
    if (it != g_svgCache.end()) return it->second.Get();

    Microsoft::WRL::ComPtr<ID2D1PathGeometry> geo;
    if (FAILED(g.d2d->CreatePathGeometry(&geo)) || !geo) return nullptr;
    Microsoft::WRL::ComPtr<ID2D1GeometrySink> sink;
    if (FAILED(geo->Open(&sink)) || !sink) return nullptr;
    sink->SetFillMode(evenodd ? D2D1_FILL_MODE_ALTERNATE : D2D1_FILL_MODE_WINDING);

    int p = 0;
    char cmd = 0;
    char prevCmd = 0;
    float cx = 0.0f, cy = 0.0f;
    float sx = 0.0f, sy = 0.0f;
    float lastCx = 0.0f, lastCy = 0.0f;
    bool figOpen = false;

    auto ensure_open = [&]() {
        if (!figOpen) {
            sink->BeginFigure(D2D1::Point2F(cx, cy), D2D1_FIGURE_BEGIN_FILLED);
            sx = cx;
            sy = cy;
            figOpen = true;
        }
    };

    while (p < len) {
        svg_skip_sep(d, len, p);
        if (p >= len) break;
        char ch = d[p];
        if ((ch >= 'A' && ch <= 'Z') || (ch >= 'a' && ch <= 'z')) {
            cmd = ch;
            p++;
        } else if (cmd == 0) {
            break;
        }

        if (cmd == 'Z' || cmd == 'z') {
            if (figOpen) {
                sink->EndFigure(D2D1_FIGURE_END_CLOSED);
                figOpen = false;
            }
            cx = sx;
            cy = sy;
            lastCx = cx;
            lastCy = cy;
            prevCmd = cmd;
            cmd = 0;
            continue;
        }

        if (cmd == 'M' || cmd == 'm') {
            float x = 0, y = 0;
            if (!svg_read_float(d, len, p, x) || !svg_read_float(d, len, p, y)) break;
            if (cmd == 'm') { x += cx; y += cy; }
            if (figOpen) {
                sink->EndFigure(D2D1_FIGURE_END_OPEN);
                figOpen = false;
            }
            cx = x; cy = y;
            sx = x; sy = y;
            lastCx = cx; lastCy = cy;
            sink->BeginFigure(D2D1::Point2F(cx, cy), D2D1_FIGURE_BEGIN_FILLED);
            figOpen = true;
            prevCmd = cmd;
            // Subsequent coordinate pairs after M/m are implicit L/l.
            cmd = (cmd == 'M') ? 'L' : 'l';
            continue;
        }

        if (cmd == 'L' || cmd == 'l') {
            float x = 0, y = 0;
            if (!svg_read_float(d, len, p, x) || !svg_read_float(d, len, p, y)) break;
            if (cmd == 'l') { x += cx; y += cy; }
            ensure_open();
            sink->AddLine(D2D1::Point2F(x, y));
            cx = x; cy = y;
            lastCx = cx; lastCy = cy;
            prevCmd = cmd;
        } else if (cmd == 'H' || cmd == 'h') {
            float x = 0;
            if (!svg_read_float(d, len, p, x)) break;
            if (cmd == 'h') x += cx;
            ensure_open();
            sink->AddLine(D2D1::Point2F(x, cy));
            cx = x;
            lastCx = cx; lastCy = cy;
            prevCmd = cmd;
        } else if (cmd == 'V' || cmd == 'v') {
            float y = 0;
            if (!svg_read_float(d, len, p, y)) break;
            if (cmd == 'v') y += cy;
            ensure_open();
            sink->AddLine(D2D1::Point2F(cx, y));
            cy = y;
            lastCx = cx; lastCy = cy;
            prevCmd = cmd;
        } else if (cmd == 'C' || cmd == 'c') {
            float x1 = 0, y1 = 0, x2 = 0, y2 = 0, x = 0, y = 0;
            if (!svg_read_float(d, len, p, x1) || !svg_read_float(d, len, p, y1) ||
                !svg_read_float(d, len, p, x2) || !svg_read_float(d, len, p, y2) ||
                !svg_read_float(d, len, p, x) || !svg_read_float(d, len, p, y)) break;
            if (cmd == 'c') {
                x1 += cx; y1 += cy; x2 += cx; y2 += cy; x += cx; y += cy;
            }
            ensure_open();
            sink->AddBezier(D2D1::BezierSegment(
                D2D1::Point2F(x1, y1), D2D1::Point2F(x2, y2), D2D1::Point2F(x, y)));
            lastCx = x2; lastCy = y2;
            cx = x; cy = y;
            prevCmd = cmd;
        } else if (cmd == 'S' || cmd == 's') {
            float x2 = 0, y2 = 0, x = 0, y = 0;
            if (!svg_read_float(d, len, p, x2) || !svg_read_float(d, len, p, y2) ||
                !svg_read_float(d, len, p, x) || !svg_read_float(d, len, p, y)) break;
            float x1 = cx, y1 = cy;
            if (prevCmd == 'C' || prevCmd == 'c' || prevCmd == 'S' || prevCmd == 's') {
                x1 = 2.0f * cx - lastCx;
                y1 = 2.0f * cy - lastCy;
            }
            if (cmd == 's') { x2 += cx; y2 += cy; x += cx; y += cy; }
            ensure_open();
            sink->AddBezier(D2D1::BezierSegment(
                D2D1::Point2F(x1, y1), D2D1::Point2F(x2, y2), D2D1::Point2F(x, y)));
            lastCx = x2; lastCy = y2;
            cx = x; cy = y;
            prevCmd = cmd;
        } else if (cmd == 'Q' || cmd == 'q') {
            float x1 = 0, y1 = 0, x = 0, y = 0;
            if (!svg_read_float(d, len, p, x1) || !svg_read_float(d, len, p, y1) ||
                !svg_read_float(d, len, p, x) || !svg_read_float(d, len, p, y)) break;
            if (cmd == 'q') { x1 += cx; y1 += cy; x += cx; y += cy; }
            ensure_open();
            sink->AddQuadraticBezier(D2D1::QuadraticBezierSegment(
                D2D1::Point2F(x1, y1), D2D1::Point2F(x, y)));
            lastCx = x1; lastCy = y1;
            cx = x; cy = y;
            prevCmd = cmd;
        } else if (cmd == 'T' || cmd == 't') {
            float x = 0, y = 0;
            if (!svg_read_float(d, len, p, x) || !svg_read_float(d, len, p, y)) break;
            float x1 = cx, y1 = cy;
            if (prevCmd == 'Q' || prevCmd == 'q' || prevCmd == 'T' || prevCmd == 't') {
                x1 = 2.0f * cx - lastCx;
                y1 = 2.0f * cy - lastCy;
            }
            if (cmd == 't') { x += cx; y += cy; }
            ensure_open();
            sink->AddQuadraticBezier(D2D1::QuadraticBezierSegment(
                D2D1::Point2F(x1, y1), D2D1::Point2F(x, y)));
            lastCx = x1; lastCy = y1;
            cx = x; cy = y;
            prevCmd = cmd;
        } else if (cmd == 'A' || cmd == 'a') {
            float rx = 0, ry = 0, xrot = 0, x = 0, y = 0;
            int large = 0, sweep = 0;
            if (!svg_read_float(d, len, p, rx) || !svg_read_float(d, len, p, ry) ||
                !svg_read_float(d, len, p, xrot) || !svg_read_flag(d, len, p, large) ||
                !svg_read_flag(d, len, p, sweep) || !svg_read_float(d, len, p, x) ||
                !svg_read_float(d, len, p, y)) break;
            if (cmd == 'a') { x += cx; y += cy; }
            ensure_open();
            rx = fabsf(rx);
            ry = fabsf(ry);
            if (rx < 1e-5f || ry < 1e-5f) {
                sink->AddLine(D2D1::Point2F(x, y));
            } else {
                sink->AddArc(D2D1::ArcSegment(
                    D2D1::Point2F(x, y),
                    D2D1::SizeF(rx, ry),
                    xrot,
                    sweep ? D2D1_SWEEP_DIRECTION_CLOCKWISE : D2D1_SWEEP_DIRECTION_COUNTER_CLOCKWISE,
                    large ? D2D1_ARC_SIZE_LARGE : D2D1_ARC_SIZE_SMALL));
            }
            cx = x; cy = y;
            lastCx = cx; lastCy = cy;
            prevCmd = cmd;
        } else {
            break;
        }

        if (!svg_has_num(d, len, p)) {
            // Next token is another command or end-of-string.
        }
    }

    if (figOpen) sink->EndFigure(D2D1_FIGURE_END_OPEN);
    if (FAILED(sink->Close())) return nullptr;
    if (g_svgCache.size() > 1024) g_svgCache.clear();
    ID2D1PathGeometry* ret = geo.Get();
    g_svgCache[std::move(key)] = std::move(geo);
    return ret;
}

static float measure_width_w(const std::wstring& w, int fam, float size, int weight) {
    uint64_t h = 1469598103934665603ull;
    for (wchar_t c : w) { h ^= (uint64_t)(c & 0xFFFF); h *= 1099511628211ull; }
    h ^= (uint64_t)(fam * 7919) + (uint64_t)(weight * 104729) + (uint64_t)(size * 64.0f);
    h *= 1099511628211ull;
    auto it = g_widthCache.find(h);
    if (it != g_widthCache.end()) return it->second;
    float width = 0.0f;
    IDWriteTextFormat* fmt = get_format(fam, size, weight);
    if (fmt && !w.empty()) {
        Microsoft::WRL::ComPtr<IDWriteTextLayout> layout;
        if (SUCCEEDED(g.dw->CreateTextLayout(w.c_str(), (UINT32)w.size(), fmt, 100000.0f, 10000.0f, &layout)) && layout) {
            DWRITE_TEXT_METRICS m{};
            if (SUCCEEDED(layout->GetMetrics(&m))) width = m.widthIncludingTrailingWhitespace;
        }
    }
    if (g_widthCache.size() > 8192) g_widthCache.clear();
    g_widthCache[h] = width;
    return width;
}

// ---------------------------------------------------------------------------
// Render target + replay
// ---------------------------------------------------------------------------
static void ensure_rt(int s, HWND hwnd, int pw, int ph) {
    float dpi = 96.0f * g.scale;
    if (g.rt[s]) {
        D2D1_SIZE_U cur = g.rt[s]->GetPixelSize();
        if ((int)cur.width != pw || (int)cur.height != ph) {
            g.rt[s]->Resize(D2D1::SizeU((UINT32)pw, (UINT32)ph));
        }
        g.rt[s]->SetDpi(dpi, dpi);
        return;
    }
    D2D1_RENDER_TARGET_PROPERTIES props = D2D1::RenderTargetProperties(
        D2D1_RENDER_TARGET_TYPE_DEFAULT,
        D2D1::PixelFormat(DXGI_FORMAT_B8G8R8A8_UNORM, D2D1_ALPHA_MODE_IGNORE),
        dpi, dpi);
    D2D1_HWND_RENDER_TARGET_PROPERTIES hw = D2D1::HwndRenderTargetProperties(
        hwnd, D2D1::SizeU((UINT32)pw, (UINT32)ph), D2D1_PRESENT_OPTIONS_NONE);
    Microsoft::WRL::ComPtr<ID2D1HwndRenderTarget> rt;
    if (FAILED(g.d2d->CreateHwndRenderTarget(props, hw, &rt)) || !rt) return;
    rt->SetTextAntialiasMode(D2D1_TEXT_ANTIALIAS_MODE_CLEARTYPE);
    rt->CreateSolidColorBrush(D2D1::ColorF(0xFFFFFFFF), &g.brush[s]);
    g.rt[s] = rt;
}

static inline D2D1_COLOR_F to_d2d_color(unsigned int c) {
    float a = (float)((c >> 24) & 255) / 255.0f;
    float r = (float)((c >> 16) & 255) / 255.0f;
    float gg = (float)((c >> 8) & 255) / 255.0f;
    float b = (float)(c & 255) / 255.0f;
    return D2D1::ColorF(r, gg, b, a);
}

static inline void set_brush_color(int s, unsigned int c) {
    g.brush[s]->SetColor(to_d2d_color(c));
}

static void replay(int s, HWND hwnd) {
    RECT rc;
    GetClientRect(hwnd, &rc);
    int pw = rc.right - rc.left, ph = rc.bottom - rc.top;
    if (pw <= 0 || ph <= 0) return;
    ensure_rt(s, hwnd, pw, ph);
    if (!g.rt[s] || !g.brush[s]) return;
    ID2D1HwndRenderTarget* rt = g.rt[s].Get();
    McCmdList& L = g.lists[s];
    rt->BeginDraw();
    rt->SetTransform(D2D1::Matrix3x2F::Identity());
    rt->Clear(to_d2d_color(L.bg | 0xFF000000u));
    int clipDepth = 0;
    const float pi = 3.14159265358979f;
    for (int i = 0; i < L.count; i++) {
        const McCmd& c = L.cmds[i];
        switch (c.type) {
            case CMD_RECT: {
                D2D1_ROUNDED_RECT rr = D2D1::RoundedRect(D2D1::RectF(c.x, c.y, c.x + c.w, c.y + c.h), c.p0, c.p0);
                set_brush_color(s, c.color);
                if (c.p1 <= 0.0f) rt->FillRoundedRectangle(rr, g.brush[s].Get());
                else rt->DrawRoundedRectangle(rr, g.brush[s].Get(), c.p1, g.roundStroke.Get());
                break;
            }
            case CMD_GRAD_RECT: {
                D2D1_GRADIENT_STOP stops[2];
                stops[0].position = 0.0f;
                stops[0].color = to_d2d_color(c.color);
                stops[1].position = 1.0f;
                stops[1].color = to_d2d_color((unsigned int)c.i0);
                Microsoft::WRL::ComPtr<ID2D1GradientStopCollection> coll;
                if (SUCCEEDED(rt->CreateGradientStopCollection(stops, 2, &coll)) && coll) {
                    Microsoft::WRL::ComPtr<ID2D1LinearGradientBrush> lgb;
                    float ex = c.i1 ? c.x : (c.x + c.w);
                    float ey = c.i1 ? (c.y + c.h) : (c.y + c.h);
                    if (SUCCEEDED(rt->CreateLinearGradientBrush(
                            D2D1::LinearGradientBrushProperties(D2D1::Point2F(c.x, c.y), D2D1::Point2F(ex, ey)),
                            coll.Get(), &lgb)) && lgb) {
                        D2D1_ROUNDED_RECT rr = D2D1::RoundedRect(D2D1::RectF(c.x, c.y, c.x + c.w, c.y + c.h), c.p0, c.p0);
                        rt->FillRoundedRectangle(rr, lgb.Get());
                    }
                }
                break;
            }
            case CMD_LINE: {
                set_brush_color(s, c.color);
                ID2D1StrokeStyle* st = c.i0 ? g.flatStroke.Get() : g.roundStroke.Get();
                rt->DrawLine(D2D1::Point2F(c.x, c.y), D2D1::Point2F(c.w, c.h), g.brush[s].Get(), c.p0, st);
                break;
            }
            case CMD_CIRCLE: {
                D2D1_ELLIPSE el = D2D1::Ellipse(D2D1::Point2F(c.x, c.y), c.w, c.w);
                set_brush_color(s, c.color);
                if (c.p0 <= 0.0f) rt->FillEllipse(el, g.brush[s].Get());
                else rt->DrawEllipse(el, g.brush[s].Get(), c.p0, g.roundStroke.Get());
                break;
            }
            case CMD_ARC: {
                Microsoft::WRL::ComPtr<ID2D1PathGeometry> geo;
                if (FAILED(g.d2d->CreatePathGeometry(&geo))) break;
                Microsoft::WRL::ComPtr<ID2D1GeometrySink> sink;
                if (FAILED(geo->Open(&sink))) break;
                float a0 = c.p0 * pi / 180.0f;
                float a1 = (c.p0 + c.p1) * pi / 180.0f;
                float sx = c.x + c.w * cosf(a0), sy = c.y + c.w * sinf(a0);
                sink->BeginFigure(D2D1::Point2F(sx, sy), D2D1_FIGURE_BEGIN_HOLLOW);
                if (fabsf(c.p1) >= 359.9f) {
                    float mx = c.x + c.w * cosf(a0 + pi), my = c.y + c.w * sinf(a0 + pi);
                    sink->AddArc(D2D1::ArcSegment(D2D1::Point2F(mx, my), D2D1::SizeF(c.w, c.w), 0.0f,
                        D2D1_SWEEP_DIRECTION_CLOCKWISE, D2D1_ARC_SIZE_SMALL));
                    sink->AddArc(D2D1::ArcSegment(D2D1::Point2F(sx, sy), D2D1::SizeF(c.w, c.w), 0.0f,
                        D2D1_SWEEP_DIRECTION_CLOCKWISE, D2D1_ARC_SIZE_SMALL));
                } else {
                    float ex = c.x + c.w * cosf(a1), ey = c.y + c.w * sinf(a1);
                    D2D1_SWEEP_DIRECTION dir = c.p1 >= 0 ? D2D1_SWEEP_DIRECTION_CLOCKWISE : D2D1_SWEEP_DIRECTION_COUNTER_CLOCKWISE;
                    D2D1_ARC_SIZE sz = fabsf(c.p1) > 180.0f ? D2D1_ARC_SIZE_LARGE : D2D1_ARC_SIZE_SMALL;
                    sink->AddArc(D2D1::ArcSegment(D2D1::Point2F(ex, ey), D2D1::SizeF(c.w, c.w), 0.0f, dir, sz));
                }
                sink->EndFigure(D2D1_FIGURE_END_OPEN);
                sink->Close();
                set_brush_color(s, c.color);
                rt->DrawGeometry(geo.Get(), g.brush[s].Get(), c.p2, g.roundStroke.Get());
                break;
            }
            case CMD_POLY: {
                int n = c.i1;
                const float* pts = L.pts.data() + c.i0;
                if (n < 2) break;
                Microsoft::WRL::ComPtr<ID2D1PathGeometry> geo;
                if (FAILED(g.d2d->CreatePathGeometry(&geo))) break;
                Microsoft::WRL::ComPtr<ID2D1GeometrySink> sink;
                if (FAILED(geo->Open(&sink))) break;
                sink->BeginFigure(D2D1::Point2F(pts[0], pts[1]), c.i3 ? D2D1_FIGURE_BEGIN_FILLED : D2D1_FIGURE_BEGIN_HOLLOW);
                for (int k = 1; k < n; k++) sink->AddLine(D2D1::Point2F(pts[2 * k], pts[2 * k + 1]));
                sink->EndFigure(c.i2 ? D2D1_FIGURE_END_CLOSED : D2D1_FIGURE_END_OPEN);
                sink->Close();
                set_brush_color(s, c.color);
                if (c.i3) rt->FillGeometry(geo.Get(), g.brush[s].Get());
                else rt->DrawGeometry(geo.Get(), g.brush[s].Get(), c.p0, g.roundStroke.Get());
                break;
            }
            case CMD_TEXT: {
                int off = c.i0, len = c.i1;
                int flags = c.i2 & 0xFFFF;
                int fam = (c.i2 >> 16) & 0xF;
                int weight = c.i3;
                if (len <= 0 || off < 0 || off + len > L.txtCount) break;
                int wn = MultiByteToWideChar(CP_UTF8, 0, L.txt.data() + off, len, nullptr, 0);
                if (wn <= 0) break;
                std::wstring w;
                w.resize((size_t)wn);
                MultiByteToWideChar(CP_UTF8, 0, L.txt.data() + off, len, w.data(), wn);
                IDWriteTextFormat* fmt = get_format(fam, c.p0, weight);
                if (!fmt) break;
                Microsoft::WRL::ComPtr<IDWriteTextLayout> layout;
                if (FAILED(g.dw->CreateTextLayout(w.c_str(), (UINT32)wn, fmt, c.w, c.h, &layout)) || !layout) break;
                if (flags & 1) layout->SetTextAlignment(DWRITE_TEXT_ALIGNMENT_CENTER);
                else if (flags & 2) layout->SetTextAlignment(DWRITE_TEXT_ALIGNMENT_TRAILING);
                else layout->SetTextAlignment(DWRITE_TEXT_ALIGNMENT_LEADING);
                if (flags & 4) layout->SetParagraphAlignment(DWRITE_PARAGRAPH_ALIGNMENT_CENTER);
                else if (flags & 64) layout->SetParagraphAlignment(DWRITE_PARAGRAPH_ALIGNMENT_FAR);
                else layout->SetParagraphAlignment(DWRITE_PARAGRAPH_ALIGNMENT_NEAR);
                if (flags & 8) layout->SetWordWrapping(DWRITE_WORD_WRAPPING_WRAP);
                else layout->SetWordWrapping(DWRITE_WORD_WRAPPING_NO_WRAP);
                if (flags & 16) {
                    DWRITE_TRIMMING tr = {DWRITE_TRIMMING_GRANULARITY_CHARACTER, 0, 0};
                    Microsoft::WRL::ComPtr<IDWriteInlineObject> sign;
                    if (SUCCEEDED(g.dw->CreateEllipsisTrimmingSign(layout.Get(), &sign)) && sign)
                        layout->SetTrimming(&tr, sign.Get());
                }
                set_brush_color(s, c.color);
                rt->DrawTextLayout(D2D1::Point2F(c.x, c.y), layout.Get(), g.brush[s].Get(), D2D1_DRAW_TEXT_OPTIONS_CLIP);
                break;
            }
            case CMD_SVG_PATH: {
                int off = c.i0, len = c.i1;
                if (len <= 0 || off < 0 || off + len > L.txtCount) break;
                bool evenodd = (c.i3 & 1) != 0;
                ID2D1PathGeometry* geo = get_svg_geometry(L.txt.data() + off, len, evenodd);
                if (!geo) break;
                float vb = (c.h > 0.0f) ? c.h : 16.0f;
                float sc = c.w / vb;
                rt->SetTransform(D2D1::Matrix3x2F::Scale(sc, sc) * D2D1::Matrix3x2F::Translation(c.x, c.y));
                set_brush_color(s, c.color);
                if (c.i2) rt->FillGeometry(geo, g.brush[s].Get());
                if (c.p0 > 0.0f) {
                    ID2D1StrokeStyle* st = (c.i3 & 2) ? g.flatStroke.Get() : g.roundStroke.Get();
                    rt->DrawGeometry(geo, g.brush[s].Get(), c.p0, st);
                }
                rt->SetTransform(D2D1::Matrix3x2F::Identity());
                break;
            }
            case CMD_PUSHCLIP: {
                rt->PushAxisAlignedClip(D2D1::RectF(c.x, c.y, c.x + c.w, c.y + c.h), D2D1_ANTIALIAS_MODE_PER_PRIMITIVE);
                clipDepth++;
                break;
            }
            case CMD_POPCLIP: {
                if (clipDepth > 0) { rt->PopAxisAlignedClip(); clipDepth--; }
                break;
            }
        }
    }
    while (clipDepth-- > 0) rt->PopAxisAlignedClip();
    HRESULT hr = rt->EndDraw();
    if (hr == D2DERR_RECREATE_TARGET) {
        g.rt[s].Reset();
        g.brush[s].Reset();
    }
}

// ---------------------------------------------------------------------------
// Scintilla notification layout (matches Scintilla 5.x SCNotification)
// ---------------------------------------------------------------------------
struct SCNotify {
    void* hwndFrom;
    uintptr_t idFrom;
    unsigned int code;
    intptr_t position;
    int ch;
    int modifiers;
    int modificationType;
    const char* text;
    intptr_t length;
    intptr_t linesAdded;
    int message;
    uintptr_t wParam;
    intptr_t lParam;
    intptr_t line;
    int foldLevelNow;
    int foldLevelPrev;
    int margin;
    int listType;
    int x;
    int y;
    int token;
    int annotationLinesAdded;
    uintptr_t updated;
    int listCompletionMethod;
    int characterSource;
};

// ---------------------------------------------------------------------------
// Popup window
// ---------------------------------------------------------------------------
bool g_sciSuppress = false;
MC_API void mc_popup_hide(void);

static void push_wm_char(WPARAM w, int surface) {
    static wchar_t pendingHigh[3] = {0, 0, 0};
    int slot = (surface >= 0 && surface < 3) ? surface : 0;
    wchar_t ch = (wchar_t)w;
    if (ch >= 0xD800 && ch <= 0xDBFF) {
        pendingHigh[slot] = ch;
        return;
    }
    unsigned int cp = (unsigned int)ch;
    if (ch >= 0xDC00 && ch <= 0xDFFF && pendingHigh[slot]) {
        cp = 0x10000u + (((unsigned int)pendingHigh[slot] - 0xD800u) << 10) + ((unsigned int)ch - 0xDC00u);
        pendingHigh[slot] = 0;
    } else {
        pendingHigh[slot] = 0;
    }
    mc_push_event(EV_CHAR, 0, 0, (int)cp, 0, 0, 0, surface);
}

static LRESULT CALLBACK popup_proc(HWND h, UINT m, WPARAM w, LPARAM l) {
    switch (m) {
        case WM_PAINT: {
            PAINTSTRUCT ps;
            BeginPaint(h, &ps);
            replay(1, h);
            EndPaint(h, &ps);
            return 0;
        }
        case WM_ERASEBKGND: return 1;
        case WM_MOUSEACTIVATE: return MA_NOACTIVATE;
        case WM_SETCURSOR: SetCursor(cursor_for(g.cursorType)); return TRUE;
        case WM_CAPTURECHANGED: {
            if ((HWND)l != h) g.popupCaptured = false;
            return 0;
        }
        case WM_MOUSEMOVE: {
            if (g.popupCaptured) SetCursor(cursor_for(g.cursorType));
            else {
                TRACKMOUSEEVENT tme{};
                tme.cbSize = sizeof(tme);
                tme.dwFlags = TME_LEAVE;
                tme.hwndTrack = h;
                TrackMouseEvent(&tme);
            }
            mc_push_event(EV_MOUSE_MOVE, mc_logical(GET_X_LPARAM(l)), mc_logical(GET_Y_LPARAM(l)),
                          mc_mods_mouse(w), (int)(w & (MK_LBUTTON | MK_RBUTTON | MK_MBUTTON)), 0, 0, 1);
            return 0;
        }
        case WM_MOUSELEAVE: {
            mc_push_event(EV_MOUSE_LEAVE, 0, 0, 0, 0, 0, 0, 1);
            return 0;
        }
        case WM_LBUTTONDOWN: case WM_RBUTTONDOWN: case WM_MBUTTONDOWN: {
            int btn = m == WM_LBUTTONDOWN ? 0 : (m == WM_RBUTTONDOWN ? 1 : 2);
            mc_push_event(EV_MOUSE_DOWN, mc_logical(GET_X_LPARAM(l)), mc_logical(GET_Y_LPARAM(l)), btn, 1, mc_mods_mouse(w), 0, 1);
            return 0;
        }
        case WM_LBUTTONUP: case WM_RBUTTONUP: case WM_MBUTTONUP: {
            int btn = m == WM_LBUTTONUP ? 0 : (m == WM_RBUTTONUP ? 1 : 2);
            mc_push_event(EV_MOUSE_UP, mc_logical(GET_X_LPARAM(l)), mc_logical(GET_Y_LPARAM(l)), btn, 1, mc_mods_mouse(w), 0, 1);
            return 0;
        }
        case WM_MOUSEWHEEL: {
            POINT pt = { (short)GET_X_LPARAM(l), (short)GET_Y_LPARAM(l) };
            ScreenToClient(h, &pt);
            mc_push_event(EV_MOUSE_WHEEL, mc_logical(pt.x), mc_logical(pt.y), GET_WHEEL_DELTA_WPARAM(w), mc_mods_mouse(w), 0, 0, 1);
            return 0;
        }
        case WM_KEYDOWN: {
            mc_track_mods((int)w, true);
            mc_push_event(EV_KEY_DOWN, 0, 0, (int)w, mc_mods_key(), 0, 0, 0);
            return 0;
        }
        case WM_KEYUP: {
            mc_track_mods((int)w, false);
            mc_push_event(EV_KEY_UP, 0, 0, (int)w, mc_mods_key(), 0, 0, 0);
            return 0;
        }
        case WM_SYSKEYDOWN: {
            int vk = (int)w;
            mc_track_mods(vk, true);
            if (vk == VK_SPACE) return 0;
            mc_push_event(EV_KEY_DOWN, 0, 0, vk, mc_mods_key(), 0, 0, 0);
            return 0;
        }
        case WM_SYSKEYUP:
            mc_track_mods((int)w, false);
            return 0;
        case WM_CHAR: {
            push_wm_char(w, 0);
            return 0;
        }
        case WM_CLOSE: return 0;
    }
    return DefWindowProcW(h, m, w, l);
}

// ---------------------------------------------------------------------------
// Main window (PyCharm-style frameless window with native resize/snap)
// ---------------------------------------------------------------------------
static LRESULT handle_nchittest(HWND h, LPARAM l) {
    POINT pt = { GET_X_LPARAM(l), GET_Y_LPARAM(l) };
    RECT wr{};
    GetWindowRect(h, &wr);
    bool zoomed = IsZoomed(h) != FALSE;
    if (!zoomed) {
        int b = (int)lroundf(6.0f * g.scale);
        if (b < 5) b = 5;
        bool left = pt.x < wr.left + b;
        bool right = pt.x >= wr.right - b;
        bool top = pt.y < wr.top + b;
        bool bottom = pt.y >= wr.bottom - b;
        if (top && left) return HTTOPLEFT;
        if (top && right) return HTTOPRIGHT;
        if (bottom && left) return HTBOTTOMLEFT;
        if (bottom && right) return HTBOTTOMRIGHT;
        if (left) return HTLEFT;
        if (right) return HTRIGHT;
        if (top) return HTTOP;
        if (bottom) return HTBOTTOM;
    }
    POINT cpt = pt;
    ScreenToClient(h, &cpt);
    int lx = mc_logical(cpt.x);
    int ly = mc_logical(cpt.y);
    if (g.customFrame && ly >= 0 && ly < g.titleDragH) {
        for (int i = 0; i < g.titleExclCount; i++) {
            const RECT& r = g.titleExcl[i];
            if (lx >= r.left && lx < r.right && ly >= r.top && ly < r.bottom) {
                return HTCLIENT;
            }
        }
        return HTCAPTION;
    }
    return HTCLIENT;
}

static LRESULT CALLBACK main_proc(HWND h, UINT m, WPARAM w, LPARAM l) {
    switch (m) {
        case WM_NCCALCSIZE: {
            if (g.customFrame && w == TRUE) {
                NCCALCSIZE_PARAMS* p = (NCCALCSIZE_PARAMS*)l;
                if (IsZoomed(h)) {
                    HMONITOR mon = MonitorFromWindow(h, MONITOR_DEFAULTTONEAREST);
                    MONITORINFO mi{};
                    mi.cbSize = sizeof(mi);
                    if (GetMonitorInfoW(mon, &mi)) {
                        p->rgrc[0] = mi.rcWork;
                    }
                }
                return 0;
            }
            break;
        }
        case WM_NCHITTEST: {
            if (g.customFrame) {
                return handle_nchittest(h, l);
            }
            break;
        }
        case WM_NCLBUTTONDBLCLK: {
            if (g.customFrame && w == HTCAPTION) {
                ShowWindow(h, IsZoomed(h) ? SW_RESTORE : SW_MAXIMIZE);
                return 0;
            }
            break;
        }
        case WM_PAINT: {
            PAINTSTRUCT ps;
            BeginPaint(h, &ps);
            replay(0, h);
            EndPaint(h, &ps);
            return 0;
        }
        case WM_ERASEBKGND: return 1;
        case WM_SIZE: {
            UINT dpi = GetDpiForWindow(h);
            if (dpi == 0) dpi = 96;
            g.scale = (float)dpi / 96.0f;
            if (g.rt[0]) g.rt[0]->SetDpi(96.0f * g.scale, 96.0f * g.scale);
            if (w == SIZE_MINIMIZED) {
                if (g.popupVisible) {
                    mc_popup_hide();
                    mc_push_event(EV_DEACTIVATE);
                }
                return 0;
            }
            mc_push_event(EV_RESIZE, 0, 0, mc_logical((int)LOWORD(l)), mc_logical((int)HIWORD(l)), (int)dpi, 0, 0);
            return 0;
        }
        case WM_MOVING:
        case WM_ENTERSIZEMOVE: {
            if (g.popupVisible && g.popupMode != 1) {
                mc_popup_hide();
                mc_push_event(EV_DEACTIVATE);
            }
            break;
        }
        case WM_DPICHANGED: {
            g.scale = (float)HIWORD(w) / 96.0f;
            RECT* r = (RECT*)l;
            if (r) SetWindowPos(h, nullptr, r->left, r->top, r->right - r->left, r->bottom - r->top, SWP_NOZORDER | SWP_NOACTIVATE);
            return 0;
        }
        case WM_GETMINMAXINFO: {
            MINMAXINFO* mmi = (MINMAXINFO*)l;
            mmi->ptMinTrackSize.x = (LONG)(g.minW * g.scale);
            mmi->ptMinTrackSize.y = (LONG)(g.minH * g.scale);
            return 0;
        }
        case WM_SETCURSOR: {
            if (LOWORD(l) == HTCLIENT) {
                SetCursor(cursor_for(g.cursorType));
                return TRUE;
            }
            break;
        }
        case WM_MOUSEMOVE: {
            if (GetCapture() == h) SetCursor(cursor_for(g.cursorType));
            TRACKMOUSEEVENT tme{};
            tme.cbSize = sizeof(tme);
            tme.dwFlags = TME_LEAVE;
            tme.hwndTrack = h;
            TrackMouseEvent(&tme);
            mc_push_event(EV_MOUSE_MOVE, mc_logical(GET_X_LPARAM(l)), mc_logical(GET_Y_LPARAM(l)),
                          mc_mods_mouse(w), (int)(w & (MK_LBUTTON | MK_RBUTTON | MK_MBUTTON)), 0, 0, 0);
            return 0;
        }
        case WM_MOUSELEAVE: mc_push_event(EV_MOUSE_LEAVE); return 0;
        case WM_LBUTTONDOWN: case WM_LBUTTONDBLCLK:
        case WM_RBUTTONDOWN: case WM_RBUTTONDBLCLK:
        case WM_MBUTTONDOWN: case WM_MBUTTONDBLCLK: {
            int btn = (m == WM_LBUTTONDOWN || m == WM_LBUTTONDBLCLK) ? 0 : ((m == WM_RBUTTONDOWN || m == WM_RBUTTONDBLCLK) ? 1 : 2);
            int clicks = (m == WM_LBUTTONDBLCLK || m == WM_RBUTTONDBLCLK || m == WM_MBUTTONDBLCLK) ? 2 : 1;
            SetFocus(h);
            SetCapture(h);
            mc_push_event(EV_MOUSE_DOWN, mc_logical(GET_X_LPARAM(l)), mc_logical(GET_Y_LPARAM(l)), btn, clicks, mc_mods_mouse(w), 0, 0);
            return 0;
        }
        case WM_LBUTTONUP: case WM_RBUTTONUP: case WM_MBUTTONUP: {
            int btn = m == WM_LBUTTONUP ? 0 : (m == WM_RBUTTONUP ? 1 : 2);
            bool hadCap = (GetCapture() == h);
            if (hadCap) ReleaseCapture();
            mc_push_event(EV_MOUSE_UP, mc_logical(GET_X_LPARAM(l)), mc_logical(GET_Y_LPARAM(l)), btn, 1, mc_mods_mouse(w), 0, 0);
            if (hadCap) refresh_cursor_under_mouse();
            return 0;
        }
        case WM_MOUSEWHEEL: {
            POINT pt = { (short)GET_X_LPARAM(l), (short)GET_Y_LPARAM(l) };
            ScreenToClient(h, &pt);
            mc_push_event(EV_MOUSE_WHEEL, mc_logical(pt.x), mc_logical(pt.y), GET_WHEEL_DELTA_WPARAM(w), mc_mods_mouse(w), 0, 0, 0);
            return 0;
        }
        case WM_KEYDOWN: {
            mc_track_mods((int)w, true);
            mc_push_event(EV_KEY_DOWN, 0, 0, (int)w, mc_mods_key(), 0, 0, 0);
            return 0;
        }
        case WM_KEYUP: {
            mc_track_mods((int)w, false);
            mc_push_event(EV_KEY_UP, 0, 0, (int)w, mc_mods_key(), 0, 0, 0);
            return 0;
        }
        case WM_SYSKEYDOWN: {
            int vk = (int)w;
            mc_track_mods(vk, true);
            int mods = mc_mods_key();
            if (vk == VK_F4 && (mods & MC_MOD_ALT)) return DefWindowProcW(h, m, w, l);
            if (vk == VK_SPACE) return DefWindowProcW(h, m, w, l);
            mc_push_event(EV_KEY_DOWN, 0, 0, vk, mods, 0, 0, 0);
            return 0;
        }
        case WM_SYSKEYUP:
            mc_track_mods((int)w, false);
            return 0;
        case WM_SYSCHAR: return 0;
        case WM_CHAR: {
            push_wm_char(w, 0);
            return 0;
        }
        case WM_SETFOCUS: mc_push_event(EV_FOCUS_IN); return 0;
        case WM_KILLFOCUS: g.mods = 0; mc_push_event(EV_FOCUS_OUT); return 0;
        case WM_ACTIVATE: {
            if (LOWORD(w) == WA_INACTIVE) {
                g.mods = 0;
                HWND next = (HWND)l;
                if (next != g.popup && next != g.welcome && next != g.hwnd) {
                    if (g.popupVisible && g.popupMode != 1) {
                        mc_popup_hide();
                    }
                    mc_push_event(EV_DEACTIVATE);
                }
            }
            return 0;
        }
        case WM_ACTIVATEAPP: {
            if (w == FALSE) {
                g.mods = 0;
                if (g.popupVisible && g.popupMode != 1) {
                    mc_popup_hide();
                }
                mc_push_event(EV_DEACTIVATE);
            }
            return 0;
        }
        case WM_NOTIFY: {
            NMHDR* nh = (NMHDR*)l;
            if (nh && (nh->hwndFrom == g.sci || (g.sci2 && nh->hwndFrom == g.sci2) || (g.sci3 && nh->hwndFrom == g.sci3))) {
                if (g_sciSuppress || nh->hwndFrom == g.sci3) return 0;
                if (nh->hwndFrom == g.sci2 && nh->code == 2028) {
                    mc_push_event(EV_SCI, 0, 0, 2028, GetDlgCtrlID(g.sci2));
                    return 0;
                }
                // Track the captured range synchronously, including undo and
                // edits in a shared view. Receive exactly one notification via sci.
                if (nh->hwndFrom == g.sci && nh->code == SCIN_MODIFIED && g.findStart >= 0) {
                    auto sc = (SCNotify*)l;
                    const int p = (int)sc->position, n = (int)sc->length;
                    if (sc->modificationType & 1) {
                        if (p < g.findStart) g.findStart += n;
                        if (p <= g.findEnd) g.findEnd += n;
                    } else if (sc->modificationType & 2) {
                        auto adjust = [=](int x) { return x <= p ? x : (x < p + n ? p : x - n); };
                        g.findStart = adjust(g.findStart);
                        g.findEnd = adjust(g.findEnd);
                    }
                }
                // A shared document reports each edit to both views. Keep one
                // copy, from the editor actually receiving keyboard input.
                HWND source = (g.sci2 && GetFocus() == g.sci2) ? g.sci2 : g.sci;
                if (nh->hwndFrom != source) return 0;
                SCNotify* sc = (SCNotify*)l;
                int code = (int)nh->code;
                if (code == SCIN_CHARADDED) {
                    int cpos = (int)SendMessageW(nh->hwndFrom, 2008, 0, 0) - 1;
                    mc_push_event(EV_SCI, 0, 0, code, cpos, sc->ch, sc->characterSource);
                } else if (code == SCIN_MODIFIED) {
                    if (sc->modificationType & 0x3)
                        mc_push_event(EV_SCI, 0, 0, code, (int)sc->position, sc->modificationType, (int)sc->linesAdded);
                } else if (code == SCIN_UPDATEUI) {
                    mc_push_event(EV_SCI, 0, 0, code, 0, (int)sc->updated, 0);
                } else if (code == SCIN_MARGINCLICK) {
                    mc_push_event(EV_SCI, 0, 0, code, (int)sc->position, sc->margin, sc->modifiers);
                } else if (code == SCIN_DWELLSTART || code == SCIN_DWELLEND) {
                    mc_push_event(EV_SCI, mc_logical(sc->x), mc_logical(sc->y), code, (int)sc->position, 0, 0);
                } else {
                    mc_push_event(EV_SCI, 0, 0, code, (int)sc->position, sc->ch, (int)sc->updated);
                }
                return 0;
            }
            return DefWindowProcW(h, m, w, l);
        }
        case WM_TIMER: {
            if (w == 1) { mc_push_event(EV_TICK); return 0; }
            break;
        }
        case WM_CLOSE: mc_push_event(EV_QUIT); return 0;
        case WM_DESTROY: KillTimer(h, 1); PostQuitMessage(0); return 0;
    }
    return DefWindowProcW(h, m, w, l);
}

// ---------------------------------------------------------------------------
// Welcome window (surface 2)
// ---------------------------------------------------------------------------
static LRESULT CALLBACK welcome_proc(HWND h, UINT m, WPARAM w, LPARAM l) {
    switch (m) {
        case WM_PAINT: {
            PAINTSTRUCT ps;
            BeginPaint(h, &ps);
            replay(2, h);
            EndPaint(h, &ps);
            return 0;
        }
        case WM_ERASEBKGND: return 1;
        case WM_SIZE: {
            UINT dpi = GetDpiForWindow(h);
            if (dpi == 0) dpi = 96;
            g.scale = (float)dpi / 96.0f;
            if (g.rt[2]) g.rt[2]->SetDpi(96.0f * g.scale, 96.0f * g.scale);
            mc_push_event(EV_RESIZE, 0, 0, mc_logical((int)LOWORD(l)), mc_logical((int)HIWORD(l)), (int)dpi, 0, 2);
            return 0;
        }
        case WM_DPICHANGED: {
            g.scale = (float)HIWORD(w) / 96.0f;
            RECT* r = (RECT*)l;
            if (r) SetWindowPos(h, nullptr, r->left, r->top, r->right - r->left, r->bottom - r->top, SWP_NOZORDER | SWP_NOACTIVATE);
            return 0;
        }
        case WM_SETCURSOR: {
            if (LOWORD(l) == HTCLIENT) {
                SetCursor(cursor_for(g.cursorType));
                return TRUE;
            }
            break;
        }
        case WM_MOUSEMOVE: {
            TRACKMOUSEEVENT tme{};
            tme.cbSize = sizeof(tme);
            tme.dwFlags = TME_LEAVE;
            tme.hwndTrack = h;
            TrackMouseEvent(&tme);
            mc_push_event(EV_MOUSE_MOVE, mc_logical(GET_X_LPARAM(l)), mc_logical(GET_Y_LPARAM(l)),
                          mc_mods_mouse(w), (int)(w & (MK_LBUTTON | MK_RBUTTON | MK_MBUTTON)), 0, 0, 2);
            return 0;
        }
        case WM_MOUSELEAVE: mc_push_event(EV_MOUSE_LEAVE, 0, 0, 0, 0, 0, 0, 2); return 0;
        case WM_LBUTTONDOWN: case WM_LBUTTONDBLCLK: {
            SetFocus(h);
            mc_push_event(EV_MOUSE_DOWN, mc_logical(GET_X_LPARAM(l)), mc_logical(GET_Y_LPARAM(l)), 0, 1, mc_mods_mouse(w), 0, 2);
            return 0;
        }
        case WM_LBUTTONUP: {
            mc_push_event(EV_MOUSE_UP, mc_logical(GET_X_LPARAM(l)), mc_logical(GET_Y_LPARAM(l)), 0, 1, mc_mods_mouse(w), 0, 2);
            return 0;
        }
        case WM_MOUSEWHEEL: {
            POINT pt = { (short)GET_X_LPARAM(l), (short)GET_Y_LPARAM(l) };
            ScreenToClient(h, &pt);
            mc_push_event(EV_MOUSE_WHEEL, mc_logical(pt.x), mc_logical(pt.y), GET_WHEEL_DELTA_WPARAM(w), mc_mods_mouse(w), 0, 0, 2);
            return 0;
        }
        case WM_KEYDOWN: {
            mc_track_mods((int)w, true);
            mc_push_event(EV_KEY_DOWN, 0, 0, (int)w, mc_mods_key(), 0, 0, 2);
            return 0;
        }
        case WM_KEYUP: {
            mc_track_mods((int)w, false);
            mc_push_event(EV_KEY_UP, 0, 0, (int)w, mc_mods_key(), 0, 0, 2);
            return 0;
        }
        case WM_CHAR: {
            push_wm_char(w, 2);
            return 0;
        }
        case WM_CLOSE: {
            mc_push_event(EV_QUIT, 0, 0, 0, 0, 0, 0, 2);
            return 0;
        }
        case WM_DESTROY: return 0;
    }
    return DefWindowProcW(h, m, w, l);
}

static COLORREF argb_to_colorref(unsigned int c) {
    return RGB((c >> 16) & 0xFF, (c >> 8) & 0xFF, c & 0xFF);
}

static void apply_dwm_attrs(HWND hwnd) {
    if (!hwnd) return;
    BOOL dark = g.darkTitle ? TRUE : FALSE;
    DwmSetWindowAttribute(hwnd, 20, &dark, sizeof(dark)); // DWMWA_USE_IMMERSIVE_DARK_MODE
    DwmSetWindowAttribute(hwnd, 19, &dark, sizeof(dark));
    DWORD corner = 2; // DWMWCP_ROUND (Windows 11)
    DwmSetWindowAttribute(hwnd, 33, &corner, sizeof(corner));
    COLORREF cap = argb_to_colorref(g.frameBg);
    COLORREF brd = argb_to_colorref(g.frameBorder);
    COLORREF txt = argb_to_colorref(g.frameText);
    DwmSetWindowAttribute(hwnd, 35, &cap, sizeof(cap)); // DWMWA_CAPTION_COLOR
    DwmSetWindowAttribute(hwnd, 34, &brd, sizeof(brd)); // DWMWA_BORDER_COLOR
    DwmSetWindowAttribute(hwnd, 36, &txt, sizeof(txt)); // DWMWA_TEXT_COLOR
}

void mc_apply_dark_title() {
    apply_dwm_attrs(g.hwnd);
    apply_dwm_attrs(g.welcome);
    if (g.popup) {
        DWORD corner = 2;
        DwmSetWindowAttribute(g.popup, 33, &corner, sizeof(corner));
    }
}

// ---------------------------------------------------------------------------
// Message pump
// ---------------------------------------------------------------------------
static ULONGLONG g_lastShiftTap = 0;
static bool g_shiftAlone = false;

static bool sci_try_smart_backspace(HWND sci) {
    if (SendMessageW(sci, 2570, 0, 0) > 1) return false; // SCI_GETSELECTIONS
    int s0 = (int)SendMessageW(sci, 2143, 0, 0); // SCI_GETSELECTIONSTART
    int s1 = (int)SendMessageW(sci, 2145, 0, 0); // SCI_GETSELECTIONEND
    if (s0 != s1 || s0 <= 0) return false;
    int len = (int)SendMessageW(sci, 2006, 0, 0); // SCI_GETLENGTH
    if (s0 >= len) return false;
    int prev = (int)SendMessageW(sci, 2007, (WPARAM)(s0 - 1), 0); // SCI_GETCHARAT
    int next = (int)SendMessageW(sci, 2007, (WPARAM)s0, 0);
    bool pair = (prev == '(' && next == ')') || (prev == '[' && next == ']') ||
                (prev == '{' && next == '}') || (prev == '"' && next == '"') ||
                (prev == '\'' && next == '\'');
    if (!pair) return false;
    SendMessageW(sci, 2078, 0, 0); // SCI_BEGINUNDOACTION
    SendMessageW(sci, 2645, (WPARAM)(s0 - 1), 2); // SCI_DELETERANGE
    SendMessageW(sci, 2079, 0, 0); // SCI_ENDUNDOACTION
    return true;
}

static bool sci_try_wrap_selection(HWND sci, wchar_t ch) {
    if (SendMessageW(sci, 2570, 0, 0) > 1) return false;
    char open_c = 0, close_c = 0;
    if (ch == L'(') { open_c = '('; close_c = ')'; }
    else if (ch == L'[') { open_c = '['; close_c = ']'; }
    else if (ch == L'{') { open_c = '{'; close_c = '}'; }
    else if (ch == L'"') { open_c = '"'; close_c = '"'; }
    else if (ch == L'\'') { open_c = '\''; close_c = '\''; }
    else return false;
    int s0 = (int)SendMessageW(sci, 2143, 0, 0); // SCI_GETSELECTIONSTART
    int s1 = (int)SendMessageW(sci, 2145, 0, 0); // SCI_GETSELECTIONEND
    if (s1 <= s0 || (s1 - s0) > 65536) return false;
    std::string sel((size_t)(s1 - s0) + 1, '\0');
    SendMessageW(sci, 2161, 0, (LPARAM)sel.data()); // SCI_GETSELTEXT
    sel.resize((size_t)(s1 - s0));
    std::string wrapped;
    wrapped.reserve(sel.size() + 2);
    wrapped.push_back(open_c);
    wrapped.append(sel);
    wrapped.push_back(close_c);
    SendMessageW(sci, 2078, 0, 0); // SCI_BEGINUNDOACTION
    SendMessageW(sci, 2170, 0, (LPARAM)wrapped.c_str()); // SCI_REPLACESEL
    SendMessageW(sci, 2160, (WPARAM)(s0 + 1), (LPARAM)(s1 + 1)); // SCI_SETSEL
    SendMessageW(sci, 2079, 0, 0); // SCI_ENDUNDOACTION
    return true;
}

// Column mode is local to a Scintilla view. SCVS_USERACCESSIBLE also
// lets Scintilla materialize spaces on short lines when the user types.
static bool column_mode(HWND h) {
    return (SendMessageW(h, 2597, 0, 0) & 2) != 0; // SCI_GETVIRTUALSPACEOPTIONS
}

static bool editor_selection_key(HWND h, int vk, int mods) {
    if (vk == VK_ESCAPE && !mods && SendMessageW(h, 2570, 0, 0) > 1) {
        auto pos = SendMessageW(h, 2008, 0, 0); // SCI_GETCURRENTPOS (primary)
        SendMessageW(h, 2556, pos, 0); // SCI_SETEMPTYSELECTION
        return true;
    }
    if (!(mods & MC_MOD_SHIFT) || !column_mode(h)) return false;
    if (mods == MC_MOD_SHIFT) {
        int op = 0;
        switch (vk) {
            case VK_UP: op = 2427; break;     // SCI_LINEUPRECTEXTEND
            case VK_DOWN: op = 2426; break;   // SCI_LINEDOWNRECTEXTEND
            case VK_LEFT: op = 2428; break;   // SCI_CHARLEFTRECTEXTEND
            case VK_RIGHT: op = 2429; break;  // SCI_CHARRIGHTRECTEXTEND
            case VK_HOME: op = 2431; break;   // SCI_VCHOMERECTEXTEND
            case VK_END: op = 2432; break;    // SCI_LINEENDRECTEXTEND
            case VK_PRIOR: op = 2433; break;  // SCI_PAGEUPRECTEXTEND
            case VK_NEXT: op = 2434; break;   // SCI_PAGEDOWNRECTEXTEND
        }
        if (op) {
            // Programmatic positioning, Undo and selection changes can leave
            // Scintilla's remembered horizontal target on a previous line.
            if (!SendMessageW(h, 2372, 0, 0))
                SendMessageW(h, 2399, 0, 0); // SCI_CHOOSECARETX
            SendMessageW(h, op, 0, 0);
            return true;
        }
    }
    if (mods == (MC_MOD_CTRL | MC_MOD_SHIFT) && (vk == VK_HOME || vk == VK_END)) {
        if (!SendMessageW(h, 2372, 0, 0)) { // SCI_SELECTIONISRECTANGLE
            auto anchor = SendMessageW(h, 2009, 0, 0);
            SendMessageW(h, 2590, anchor, 0); // SCI_SETRECTANGULARSELECTIONANCHOR
        }
        auto pos = vk == VK_HOME ? 0 : SendMessageW(h, 2006, 0, 0);
        SendMessageW(h, 2588, pos, 0); // SCI_SETRECTANGULARSELECTIONCARET
        SendMessageW(h, 2169, 0, 0);
        return true;
    }
    return false;
}

static bool editor_selection_mouse(const MSG& msg) {
    static HWND drag = nullptr;
    static bool rectangle = false;
    static int index = -1;
    const HWND h = msg.hwnd;
    const int x = GET_X_LPARAM(msg.lParam), y = GET_Y_LPARAM(msg.lParam);
    if (drag && GetCapture() != drag) drag = nullptr;
    const bool begin = msg.message == WM_LBUTTONDOWN || msg.message == WM_LBUTTONDBLCLK;
    const bool finish = msg.message == WM_LBUTTONUP;
    if (begin) {
        const int mods = mc_mods_mouse(msg.wParam);
        const bool extra = mods == MC_MOD_ALT;
        rectangle = (mods == (MC_MOD_ALT | MC_MOD_SHIFT)) || (!mods && column_mode(h));
        if (!extra && !rectangle) return false;
        int margin = (int)SendMessageW(h, 2156, 0, 0);
        for (int i = 0; i < 5; ++i) margin += (int)SendMessageW(h, 2243, i, 0);
        if (x < margin) return false;
        SetFocus(h);
        const auto pos = SendMessageW(h, 2022, x, y); // SCI_POSITIONFROMPOINT
        if (pos < 0) return false;
        if (extra) {
            const int count = (int)SendMessageW(h, 2570, 0, 0);
            for (int i = 0; i < count; ++i) {
                if (SendMessageW(h, 2577, i, 0) == pos) {
                    if (count > 1) SendMessageW(h, 2671, i, 0); // SCI_DROPSELECTIONN
                    return true;
                }
            }
            if (count >= 1000) return true;
            auto a = pos, b = pos;
            if (msg.message == WM_LBUTTONDBLCLK) {
                a = SendMessageW(h, 2266, pos, 1); // SCI_WORDSTARTPOSITION
                b = SendMessageW(h, 2267, pos, 1); // SCI_WORDENDPOSITION
            }
            SendMessageW(h, 2573, b, a); // SCI_ADDSELECTION
            index = (int)SendMessageW(h, 2575, 0, 0);
            if (msg.message == WM_LBUTTONDBLCLK) return true;
        } else {
            SendMessageW(h, 2556, pos, 0);
            SendMessageW(h, 2590, pos, 0);
        }
        drag = h;
        SetCapture(h);
    } else if (drag != h || (!finish && msg.message != WM_MOUSEMOVE)) {
        return false;
    }
    auto pos = SendMessageW(h, 2022, x, y);
    if (pos >= 0 && rectangle) {
        int space = 0;
        auto line = SendMessageW(h, 2166, pos, 0);
        if (column_mode(h) && pos == SendMessageW(h, 2136, line, 0)) {
            auto endX = SendMessageW(h, 2164, 0, pos); // SCI_POINTXFROMPOSITION
            int sw = (int)SendMessageW(h, 2276, 32, (LPARAM)" "); // SCI_TEXTWIDTH
            if (sw > 0 && x > endX) space = (int)(x - endX + sw / 2) / sw;
        }
        if (begin) SendMessageW(h, 2594, space, 0);
        SendMessageW(h, 2588, pos, 0);
        SendMessageW(h, 2592, space, 0);
    } else if (pos >= 0 && !begin && index >= 0) {
        SendMessageW(h, 2576, index, pos); // SCI_SETSELECTIONNCARET
    }
    if (finish) {
        SendMessageW(h, 2399, 0, 0);
        drag = nullptr;
        ReleaseCapture();
    }
    return true;
}

static void pump_messages() {
    static HWND controlEditor = nullptr;
    static ULONGLONG lastControlTap = 0;
    static bool controlAlone = false, cloneHeld = false;
    MSG msg;
    while (PeekMessageW(&msg, nullptr, 0, 0, PM_REMOVE)) {
        if (msg.message == WM_QUIT) { mc_push_event(EV_QUIT); continue; }
        bool editing = msg.hwnd && (msg.hwnd == g.sci || msg.hwnd == g.sci2) && !g.popupVisible;
        if (msg.message == WM_LBUTTONDOWN || msg.message == WM_RBUTTONDOWN || msg.message == WM_MBUTTONDOWN) {
            lastControlTap = 0;
            controlAlone = cloneHeld = false;
            g_shiftAlone = false;
            g_lastShiftTap = 0;
        }
        if (msg.message == WM_KEYDOWN || msg.message == WM_SYSKEYDOWN) {
            int vk = (int)msg.wParam;
            mc_track_mods(vk, true);
            if (vk == VK_CONTROL || vk == VK_LCONTROL || vk == VK_RCONTROL) {
                if (!(msg.lParam & 0x40000000)) {
                    controlAlone = editing && mc_mods_key() == MC_MOD_CTRL;
                    cloneHeld = controlAlone && controlEditor == msg.hwnd && lastControlTap &&
                                GetTickCount64() - lastControlTap <= 360;
                    controlEditor = msg.hwnd;
                    lastControlTap = 0;
                }
            } else {
                controlAlone = false;
                lastControlTap = 0;
                if (cloneHeld && editing && controlEditor == msg.hwnd && mc_mods_key() == MC_MOD_CTRL &&
                    (vk == VK_UP || vk == VK_DOWN)) {
                    mc_push_event(EV_KEY_DOWN, 0, 0, vk == VK_UP ? 0xFFFD : 0xFFFE, 0, 0, 0, 0);
                    continue;
                }
                cloneHeld = false;
            }
            if (vk == VK_SHIFT || vk == VK_LSHIFT || vk == VK_RSHIFT) {
                if ((msg.lParam & 0x40000000) == 0 &&
                    !(GetKeyState(VK_CONTROL) & 0x8000) && !(GetKeyState(VK_MENU) & 0x8000)) {
                    g_shiftAlone = true;
                } else {
                    g_shiftAlone = false;
                }
            } else {
                g_shiftAlone = false;
                g_lastShiftTap = 0;
            }
        } else if (msg.message == WM_KEYUP || msg.message == WM_SYSKEYUP) {
            int vk = (int)msg.wParam;
            mc_track_mods(vk, false);
            if (vk == VK_CONTROL || vk == VK_LCONTROL || vk == VK_RCONTROL) {
                lastControlTap = controlAlone && editing ? GetTickCount64() : 0;
                controlAlone = cloneHeld = false;
            }
            if ((vk == VK_SHIFT || vk == VK_LSHIFT || vk == VK_RSHIFT) && g_shiftAlone) {
                g_shiftAlone = false;
                ULONGLONG now = GetTickCount64();
                if (g_lastShiftTap != 0 && (now - g_lastShiftTap) <= 360 && !g.welcomeVisible) {
                    g_lastShiftTap = 0;
                    mc_push_event(EV_KEY_DOWN, 0, 0, 0xFFFF, 0, 0, 0, 0);
                } else {
                    g_lastShiftTap = now;
                }
            }
        }
        if (g.sci2 && msg.hwnd == g.sci2 &&
            (msg.message == WM_LBUTTONDOWN || msg.message == WM_RBUTTONDOWN)) {
            SetFocus(g.sci2);
        }
        if (editing && msg.message >= WM_MOUSEFIRST && msg.message <= WM_MOUSELAST && editor_selection_mouse(msg)) {
            if (g.sci2 && GetFocus() == g.sci2) break;
            continue;
        }
        // Ctrl+Click in Scintilla -> PyCharm Go to Declaration
        if (msg.message == WM_LBUTTONDOWN &&
            ((g.sci && msg.hwnd == g.sci) || (g.sci2 && msg.hwnd == g.sci2))) {
            bool ctrl = (GetKeyState(VK_CONTROL) & 0x8000) != 0;
            bool alt = (GetKeyState(VK_MENU) & 0x8000) != 0;
            bool shift = (GetKeyState(VK_SHIFT) & 0x8000) != 0;
            if (ctrl && !alt && !shift) {
                int lx = GET_X_LPARAM(msg.lParam);
                int ly = GET_Y_LPARAM(msg.lParam);
                int pos = (int)SendMessageW(msg.hwnd, 2023, (WPARAM)lx, (LPARAM)ly); // SCI_POSITIONFROMPOINTCLOSE
                if (pos >= 0) {
                    SendMessageW(msg.hwnd, 2025, (WPARAM)pos, 0); // SCI_GOTOPOS
                    mc_push_event(EV_SCI, mc_logical(lx), mc_logical(ly), 9001, pos, 0, 0, 0);
                    continue;
                }
            }
        }
        if ((msg.message == WM_RBUTTONUP || msg.message == WM_CONTEXTMENU) &&
            ((g.sci && msg.hwnd == g.sci) || (g.sci2 && msg.hwnd == g.sci2))) {
            if (msg.message == WM_RBUTTONUP) {
                POINT pt = { GET_X_LPARAM(msg.lParam), GET_Y_LPARAM(msg.lParam) };
                int gutter=0;
                for(int m=0; m<=4; ++m) gutter+=(int)SendMessageW(msg.hwnd,2243,m,0); // SCI_GETMARGINWIDTHN
                if(pt.x>=0 && pt.x<gutter) {
                    int pos=(int)SendMessageW(msg.hwnd,2022,gutter+1,pt.y); // SCI_POSITIONFROMPOINT
                    if(pos>=0) mc_push_event(EV_SCI,0,0,SCIN_MARGINCLICK,pos,4,-1);
                    continue;
                }
                ClientToScreen(msg.hwnd, &pt);
                ScreenToClient(g.hwnd, &pt);
                mc_push_event(EV_MOUSE_DOWN, mc_logical(pt.x), mc_logical(pt.y), 1, 1, mc_mods_mouse(msg.wParam), 1, 0);
            }
            continue;
        }
        // PyCharm Wrap Selection with quotes/brackets when typing into Scintilla
        if (msg.message == WM_CHAR &&
            ((g.sci && msg.hwnd == g.sci) || (g.sci2 && msg.hwnd == g.sci2)) &&
            !g.popupVisible) {
            if (sci_try_wrap_selection(msg.hwnd, (wchar_t)msg.wParam)) {
                continue;
            }
        }
        if ((msg.message == WM_KEYDOWN || msg.message == WM_SYSKEYDOWN) &&
            msg.hwnd != g.hwnd && msg.hwnd != g.welcome) {
            int vk = (int)msg.wParam;
            int mods = mc_mods_key();
            if (g.popupVisible && (g.popupMode == 1 || g.popupMode == 2) &&
                (vk == VK_UP || vk == VK_DOWN || vk == VK_RETURN || vk == VK_TAB || vk == VK_ESCAPE)) {
                mc_push_event(EV_KEY_DOWN, 0, 0, vk, mods, 1, 0, 0);
                continue;
            }
            if (g.popupVisible && g.popupMode == 0 && vk == VK_ESCAPE) {
                mc_push_event(EV_KEY_DOWN, 0, 0, vk, mods, 1, 0, 0);
                continue;
            }
            if (vk == VK_BACK && mods == 0 && !g.popupVisible &&
                ((g.sci && msg.hwnd == g.sci) || (g.sci2 && msg.hwnd == g.sci2))) {
                if (sci_try_smart_backspace(msg.hwnd)) {
                    continue;
                }
            }
            if (editing && editor_selection_key(msg.hwnd, vk, mods)) continue;
            if (mc_is_global_shortcut(vk, mods)) {
                mc_push_event(EV_KEY_DOWN, 0, 0, vk, mods, 1, 0, 0);
                continue;
            }
        }
        TranslateMessage(&msg);
        DispatchMessageW(&msg);
        // Give the app a chance to change the active tab before typing.
        if (g.sci2 && GetFocus() == g.sci2 && g.evHead != g.evTail) break;
    }
}

// ---------------------------------------------------------------------------
// Exported: lifecycle
// ---------------------------------------------------------------------------
BOOL WINAPI DllMain(HINSTANCE hinst, DWORD reason, LPVOID) {
    if (reason == DLL_PROCESS_ATTACH) {
        g.hinst = hinst;
        DisableThreadLibraryCalls(hinst);
    }
    return TRUE;
}

MC_API int mc_init(void) {
    typedef BOOL(WINAPI * SetDpiCtxFn)(DPI_AWARENESS_CONTEXT);
    HMODULE u32 = GetModuleHandleW(L"user32.dll");
    auto setDpi = (SetDpiCtxFn)GetProcAddress(u32, "SetProcessDpiAwarenessContext");
    if (setDpi) setDpi((DPI_AWARENESS_CONTEXT)(-4));
    else SetProcessDPIAware();
    HRESULT hr = CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED | COINIT_DISABLE_OLE1DDE);
    if (FAILED(hr) && hr != RPC_E_CHANGED_MODE) return 0;
    {
        ID2D1Factory* rawFactory = nullptr;
        HRESULT fr = D2D1CreateFactory(D2D1_FACTORY_TYPE_SINGLE_THREADED, &rawFactory);
        if (FAILED(fr) || !rawFactory) return 0;
        g.d2d.Attach(rawFactory);
    }
    if (FAILED(DWriteCreateFactory(DWRITE_FACTORY_TYPE_SHARED, __uuidof(IDWriteFactory), (IUnknown**)&g.dw)) || !g.dw) return 0;
    D2D1_STROKE_STYLE_PROPERTIES sp = D2D1::StrokeStyleProperties(
        D2D1_CAP_STYLE_ROUND, D2D1_CAP_STYLE_ROUND, D2D1_CAP_STYLE_ROUND,
        D2D1_LINE_JOIN_ROUND, 10.0f, D2D1_DASH_STYLE_SOLID, 0.0f);
    g.d2d->CreateStrokeStyle(sp, nullptr, 0, &g.roundStroke);
    D2D1_STROKE_STYLE_PROPERTIES fp = D2D1::StrokeStyleProperties(
        D2D1_CAP_STYLE_FLAT, D2D1_CAP_STYLE_FLAT, D2D1_CAP_STYLE_FLAT,
        D2D1_LINE_JOIN_MITER, 10.0f, D2D1_DASH_STYLE_SOLID, 0.0f);
    g.d2d->CreateStrokeStyle(fp, nullptr, 0, &g.flatStroke);
    load_bundled_fonts();
    choose_families();

    WNDCLASSEXW wc{};
    wc.cbSize = sizeof(wc);
    wc.style = CS_DBLCLKS;
    wc.lpfnWndProc = main_proc;
    wc.hInstance = g.hinst;
    wc.hCursor = LoadCursorW(nullptr, IDC_ARROW);
    wc.lpszClassName = L"moJoJoMainWindow";
    if (!RegisterClassExW(&wc)) return 0;

    WNDCLASSEXW wc2{};
    wc2.cbSize = sizeof(wc2);
    wc2.style = CS_DROPSHADOW;
    wc2.lpfnWndProc = popup_proc;
    wc2.hInstance = g.hinst;
    wc2.hCursor = LoadCursorW(nullptr, IDC_ARROW);
    wc2.lpszClassName = L"moJoJoPopupWindow";
    if (!RegisterClassExW(&wc2)) return 0;

    g.popup = CreateWindowExW(WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE, L"moJoJoPopupWindow", L"",
                              WS_POPUP | WS_CLIPCHILDREN, 0, 0, 100, 100, nullptr, nullptr, g.hinst, nullptr);

    WNDCLASSEXW wc3{};
    wc3.cbSize = sizeof(wc3);
    wc3.style = CS_DBLCLKS;
    wc3.lpfnWndProc = welcome_proc;
    wc3.hInstance = g.hinst;
    wc3.hCursor = LoadCursorW(nullptr, IDC_ARROW);
    wc3.lpszClassName = L"moJoJoWelcomeWindow";
    if (!RegisterClassExW(&wc3)) return 0;
    mc_procs_init();
    return 1;
}

MC_API int mc_welcome_create(const char* title, int title_len, int wlogical, int hlogical) {
    if (!g.hinst) return 0;
    // The welcome screen is hidden when a file opens. Reuse it on return.
    if (g.welcome) return 1;
    HMODULE u32 = GetModuleHandleW(L"user32.dll");
    typedef UINT(WINAPI * GetDpiForSystemFn)();
    auto getDpiForSystem = (GetDpiForSystemFn)GetProcAddress(u32, "GetDpiForSystem");
    UINT dpi = getDpiForSystem ? getDpiForSystem() : 96;
    if (dpi == 0) dpi = 96;
    g.scale = (float)dpi / 96.0f;
    DWORD style = WS_OVERLAPPED | WS_CAPTION | WS_SYSMENU | WS_MINIMIZEBOX | WS_CLIPCHILDREN;
    RECT rc = {0, 0, (LONG)(wlogical * g.scale), (LONG)(hlogical * g.scale)};
    typedef BOOL(WINAPI * AdjustForDpiFn)(LPRECT, DWORD, BOOL, DWORD, UINT);
    auto adjustForDpi = (AdjustForDpiFn)GetProcAddress(u32, "AdjustWindowRectExForDpi");
    if (adjustForDpi) adjustForDpi(&rc, style, FALSE, 0, dpi);
    else AdjustWindowRect(&rc, style, FALSE);
    int sw = GetSystemMetrics(SM_CXSCREEN), sh = GetSystemMetrics(SM_CYSCREEN);
    RECT work = {0, 0, sw, sh};
    SystemParametersInfoW(SPI_GETWORKAREA, 0, &work, 0);
    int ww = rc.right - rc.left, wh = rc.bottom - rc.top;
    int maxw = work.right - work.left, maxh = work.bottom - work.top;
    if (ww > maxw) ww = maxw;
    if (wh > maxh) wh = maxh;
    int x = work.left + (maxw - ww) / 2, y = work.top + (maxh - wh) / 2;
    if (x < 0) x = 0;
    if (y < 0) y = 0;
    std::wstring wt = mc_utf8_to_wide(title, title_len);
    g.welcome = CreateWindowExW(0, L"moJoJoWelcomeWindow", wt.c_str(), style, x, y, ww, wh,
                                nullptr, nullptr, g.hinst, nullptr);
    if (!g.welcome) return 0;
    if (g.iconBig) SendMessageW(g.welcome, WM_SETICON, ICON_BIG, (LPARAM)g.iconBig);
    if (g.iconSmall) SendMessageW(g.welcome, WM_SETICON, ICON_SMALL, (LPARAM)g.iconSmall);
    apply_dwm_attrs(g.welcome);
    return 1;
}

MC_API void mc_welcome_show(int visible) {
    if (!g.welcome) return;
    if (visible) {
        ShowWindow(g.welcome, SW_SHOW);
        SetForegroundWindow(g.welcome);
        g.welcomeVisible = true;
    } else {
        ShowWindow(g.welcome, SW_HIDE);
        g.welcomeVisible = false;
    }
}

MC_API int mc_welcome_is_visible(void) {
    return (g.welcome && g.welcomeVisible) ? 1 : 0;
}

MC_API void mc_welcome_client_size(int* out2) {
    if (!out2) return;
    if (!g.welcome) { out2[0] = 0; out2[1] = 0; return; }
    RECT rc;
    GetClientRect(g.welcome, &rc);
    out2[0] = mc_logical(rc.right - rc.left);
    out2[1] = mc_logical(rc.bottom - rc.top);
}

MC_API void mc_welcome_close(void) {
    if (g.welcome) {
        DestroyWindow(g.welcome);
        g.welcome = nullptr;
        g.welcomeVisible = false;
    }
}

MC_API int mc_window_create(const char* title, int title_len, int wlogical, int hlogical) {
    if (!g.hinst || g.hwnd) return 0;
    HMODULE u32 = GetModuleHandleW(L"user32.dll");
    typedef UINT(WINAPI * GetDpiForSystemFn)();
    auto getDpiForSystem = (GetDpiForSystemFn)GetProcAddress(u32, "GetDpiForSystem");
    UINT dpi = getDpiForSystem ? getDpiForSystem() : 96;
    if (dpi == 0) dpi = 96;
    g.scale = (float)dpi / 96.0f;
    DWORD style = WS_OVERLAPPEDWINDOW | WS_CLIPCHILDREN;
    int ww = (int)lroundf((float)wlogical * g.scale);
    int wh = (int)lroundf((float)hlogical * g.scale);
    int sw = GetSystemMetrics(SM_CXSCREEN), sh = GetSystemMetrics(SM_CYSCREEN);
    RECT work = {0, 0, sw, sh};
    SystemParametersInfoW(SPI_GETWORKAREA, 0, &work, 0);
    int maxw = work.right - work.left, maxh = work.bottom - work.top;
    if (ww > maxw) ww = maxw;
    if (wh > maxh) wh = maxh;
    int x = work.left + (maxw - ww) / 2, y = work.top + (maxh - wh) / 2;
    if (x < 0) x = 0;
    if (y < 0) y = 0;
    std::wstring wt = mc_utf8_to_wide(title, title_len);
    g.hwnd = CreateWindowExW(0, L"moJoJoMainWindow", wt.c_str(), style, x, y, ww, wh,
                             nullptr, nullptr, g.hinst, nullptr);
    if (!g.hwnd) return 0;
    if (g.customFrame) {
        // Keep a thin 1px DWM shadow frame around the frameless window.
        MARGINS margins = {0, 0, 0, 1};
        DwmExtendFrameIntoClientArea(g.hwnd, &margins);
        SetWindowPos(g.hwnd, nullptr, 0, 0, 0, 0, SWP_FRAMECHANGED | SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
    }
    mc_apply_dark_title();
    ShowWindow(g.hwnd, SW_HIDE);
    UpdateWindow(g.hwnd);
    return 1;
}

MC_API void mc_set_frame_colors(unsigned int bg, unsigned int border, unsigned int text) {
    g.frameBg = bg;
    g.frameBorder = border;
    g.frameText = text;
    mc_apply_dark_title();
}

MC_API void mc_set_header_bar(int drag_h) {
    g.titleDragH = drag_h;
}

MC_API void mc_header_reset(void) {
    g.titleExclCount = 0;
}

MC_API void mc_header_exclude(int x, int y, int w, int h) {
    if (g.titleExclCount >= MC_HDR_RECT_MAX) return;
    g.titleExcl[g.titleExclCount++] = { x, y, x + w, y + h };
}

MC_API void mc_show_window(void) {
    if (g.hwnd) ShowWindow(g.hwnd, SW_SHOW);
}

MC_API void mc_quit(void) {
    if (g.hwnd) DestroyWindow(g.hwnd);
}

MC_API void mc_set_title(const char* utf8, int len) {
    if (g.hwnd) SetWindowTextW(g.hwnd, mc_utf8_to_wide(utf8, len).c_str());
}

MC_API void mc_set_dark_title(int dark) {
    g.darkTitle = dark != 0;
    mc_apply_dark_title();
}

MC_API void mc_set_min_size(int w, int h) {
    g.minW = w;
    g.minH = h;
}

MC_API float mc_get_dpi_scale(void) {
    if (g.hwnd) {
        UINT dpi = GetDpiForWindow(g.hwnd);
        if (dpi) g.scale = (float)dpi / 96.0f;
    }
    return g.scale;
}

MC_API void mc_client_size(int* out2) {
    if (!out2) return;
    if (!g.hwnd) { out2[0] = 0; out2[1] = 0; return; }
    // Jobs still update the layout while minimized. Windows reports the
    // icon's size in that state, which would overwrite the saved workspace.
    static int lastWidth = 0, lastHeight = 0;
    RECT rc{};
    if (!IsIconic(g.hwnd) && GetClientRect(g.hwnd, &rc) && rc.right > 0 && rc.bottom > 0) {
        lastWidth = mc_logical(rc.right - rc.left);
        lastHeight = mc_logical(rc.bottom - rc.top);
    }
    out2[0] = lastWidth;
    out2[1] = lastHeight;
}

MC_API int mc_window_is_maximized(void) {
    return g.hwnd && IsZoomed(g.hwnd) ? 1 : 0;
}

MC_API int mc_window_is_visible(void) {
    return g.hwnd && IsWindowVisible(g.hwnd) ? 1 : 0;
}

MC_API void mc_minimize(void) { if (g.hwnd) ShowWindow(g.hwnd, SW_MINIMIZE); }
MC_API void mc_maximize(void) { if (g.hwnd) ShowWindow(g.hwnd, SW_MAXIMIZE); }
MC_API void mc_restore(void) { if (g.hwnd) ShowWindow(g.hwnd, SW_RESTORE); }

MC_API void mc_window_get_rect(int* out4) {
    if (!g.hwnd || !out4) return;
    RECT rc;
    GetWindowRect(g.hwnd, &rc);
    out4[0] = rc.left; out4[1] = rc.top; out4[2] = rc.right - rc.left; out4[3] = rc.bottom - rc.top;
}

MC_API void mc_window_set_rect(int x, int y, int w, int h) {
    if (!g.hwnd) return;
    SetWindowPos(g.hwnd, nullptr, x, y, w, h, SWP_NOZORDER | SWP_NOACTIVATE);
}

MC_API void mc_set_cursor(int type) {
    g.cursorType = type;
    apply_cursor_if_owned(type);
}

MC_API void mc_focus_main(void) {
    if (g.welcome && g.welcomeVisible) SetFocus(g.welcome);
    else if (g.hwnd) SetFocus(g.hwnd);
}

MC_API void mc_main_show(int visible) {
    if (!g.hwnd) return;
    if (visible) {
        ShowWindow(g.hwnd, SW_SHOW);
        SetForegroundWindow(g.hwnd);
    } else {
        ShowWindow(g.hwnd, SW_HIDE);
    }
}

MC_API int mc_focus_state(void) {
    HWND f = GetFocus();
    if (!f) return 0;
    if (f == g.sci || (g.sci2 && f == g.sci2) || (g.sci3 && f == g.sci3)) return 2;
    if (f == g.hwnd) return 1;
    if (g.hwnd && GetAncestor(f, GA_ROOT) == g.hwnd) return 1;
    if (g.welcome && (f == g.welcome || GetAncestor(f, GA_ROOT) == g.welcome)) return 1;
    return 0;
}

MC_API int mc_foreground(void) {
    HWND fg = GetForegroundWindow();
    if (g.welcome && g.welcomeVisible && fg == g.welcome) return 1;
    return g.hwnd && fg == g.hwnd ? 1 : 0;
}

MC_API int mc_pump(int timeout_ms) {
    pump_messages();
    int count = (g.evHead - g.evTail + MC_EVENT_MAX) % MC_EVENT_MAX;
    if (count == 0 && timeout_ms > 0) {
        MsgWaitForMultipleObjects(0, nullptr, FALSE, (DWORD)timeout_ms, QS_ALLINPUT);
        pump_messages();
        count = (g.evHead - g.evTail + MC_EVENT_MAX) % MC_EVENT_MAX;
    }
    return count;
}

MC_API int mc_next_event(int* out) {
    if (g.evHead == g.evTail) return 0;
    McEvent& e = g.events[g.evTail];
    if (out) {
        out[0] = e.type; out[1] = e.x; out[2] = e.y; out[3] = e.a;
        out[4] = e.b; out[5] = e.c; out[6] = e.d; out[7] = e.surface;
    }
    g.evTail = (g.evTail + 1) % MC_EVENT_MAX;
    return 1;
}

MC_API void mc_set_animating(int on) {
    if (!g.hwnd) return;
    if (on && !g.animating) SetTimer(g.hwnd, 1, 16, nullptr);
    else if (!on && g.animating) KillTimer(g.hwnd, 1);
    g.animating = on != 0;
}

// ---------------------------------------------------------------------------
// Exported: popup surface
// ---------------------------------------------------------------------------
MC_API void mc_popup_show_ex(int x, int y, int w, int h, int capture) {
    if (!g.popup || !g.hwnd) return;
    HWND owner = mc_active_hwnd();
    if (!owner || !IsWindowVisible(owner) || IsIconic(owner)) return;
    HWND fg = GetForegroundWindow();
    if (fg && fg != owner && fg != g.hwnd && fg != g.welcome && fg != g.popup &&
        GetAncestor(fg, GA_ROOT) != owner) {
        return;
    }
    SetWindowLongPtrW(g.popup, GWLP_HWNDPARENT, (LONG_PTR)owner);
    POINT pt = { (LONG)lroundf((float)x * g.scale), (LONG)lroundf((float)y * g.scale) };
    ClientToScreen(owner, &pt);
    int pw = (int)lroundf((float)w * g.scale), ph = (int)lroundf((float)h * g.scale);
    if (pw < 1) pw = 1;
    if (ph < 1) ph = 1;
    SetWindowPos(g.popup, HWND_TOP, pt.x, pt.y, pw, ph, SWP_NOACTIVATE | SWP_SHOWWINDOW);
    g.popupVisible = true;
    g.popupMode = capture;
    g.cursorType = 0;
    if (capture == 1) {
        if (!g.popupCaptured) {
            SetCapture(g.popup);
            g.popupCaptured = true;
        }
        SetCursor(cursor_for(0));
    } else {
        if (g.popupCaptured) {
            if (GetCapture() == g.popup) ReleaseCapture();
            g.popupCaptured = false;
        }
        apply_cursor_if_owned(0);
    }
    InvalidateRect(g.popup, nullptr, FALSE);
}

MC_API void mc_popup_show(int x, int y, int w, int h) {
    mc_popup_show_ex(x, y, w, h, 1);
}

MC_API void mc_popup_hide(void) {
    bool wasVisible = g.popupVisible;
    if (g.popup) {
        if (g.popupCaptured) {
            if (GetCapture() == g.popup) ReleaseCapture();
            g.popupCaptured = false;
        }
        ShowWindow(g.popup, SW_HIDE);
    }
    g.popupVisible = false;
    g.popupMode = 0;
    g.cursorType = 0;
    if (wasVisible) refresh_cursor_under_mouse();
}

MC_API int mc_popup_is_visible(void) {
    return g.popupVisible ? 1 : 0;
}

// ---------------------------------------------------------------------------
// Exported: display list recording
// ---------------------------------------------------------------------------
MC_API void mc_set_surface_bg(int s, unsigned int color) {
    if (s >= 0 && s < 3) {
        g.lists[s].bg = color;
        if (s == 0 && g.popup) g.lists[1].bg = g.lists[0].bg;
    }
}

MC_API void mc_frame_begin(int s) {
    if (s < 0 || s > 2) return;
    McCmdList& L = g.lists[s];
    L.ensure_alloc();
    L.count = 0;
    L.ptCount = 0;
    L.txtCount = 0;
    L.clipPops = 0;
    L.ready = true;
}

MC_API void mc_frame_end(int s) {
    if (s < 0 || s > 2) return;
    McCmdList& L = g.lists[s];
    while (L.clipPops > 0 && L.count < MC_CMD_MAX) {
        McCmd c{};
        c.type = CMD_POPCLIP;
        L.cmds[L.count++] = c;
        L.clipPops--;
    }
    HWND h = (s == 0) ? g.hwnd : (s == 1 ? g.popup : g.welcome);
    if (h && (s == 0 || (s == 1 && g.popupVisible) || (s == 2 && g.welcomeVisible)))
        InvalidateRect(h, nullptr, FALSE);
}

MC_API void mc_invalidate(void) {
    if (g.hwnd) InvalidateRect(g.hwnd, nullptr, FALSE);
    if (g.popup && g.popupVisible) InvalidateRect(g.popup, nullptr, FALSE);
    if (g.welcome && g.welcomeVisible) InvalidateRect(g.welcome, nullptr, FALSE);
}

MC_API void mc_draw_rect(int s, float x, float y, float w, float h, unsigned int color, float radius, float stroke) {
    if (s < 0 || s > 2) return;
    McCmdList& L = g.lists[s];
    if (L.count >= MC_CMD_MAX) return;
    McCmd c{};
    c.type = CMD_RECT;
    c.x = x; c.y = y; c.w = w; c.h = h;
    c.p0 = radius; c.p1 = stroke;
    c.color = color;
    L.cmds[L.count++] = c;
}

MC_API void mc_draw_grad_rect(int s, float x, float y, float w, float h, unsigned int c0, unsigned int c1, float radius, int vertical) {
    if (s < 0 || s > 2) return;
    McCmdList& L = g.lists[s];
    if (L.count >= MC_CMD_MAX) return;
    McCmd c{};
    c.type = CMD_GRAD_RECT;
    c.x = x; c.y = y; c.w = w; c.h = h;
    c.p0 = radius;
    c.color = c0;
    c.i0 = (int)c1;
    c.i1 = vertical;
    L.cmds[L.count++] = c;
}

MC_API void mc_draw_line(int s, float x1, float y1, float x2, float y2, unsigned int color, float width) {
    if (s < 0 || s > 2) return;
    McCmdList& L = g.lists[s];
    if (L.count >= MC_CMD_MAX) return;
    McCmd c{};
    c.type = CMD_LINE;
    c.x = x1; c.y = y1; c.w = x2; c.h = y2;
    c.p0 = width;
    c.color = color;
    L.cmds[L.count++] = c;
}

MC_API void mc_draw_circle(int s, float cx, float cy, float r, unsigned int color, float stroke) {
    if (s < 0 || s > 2) return;
    McCmdList& L = g.lists[s];
    if (L.count >= MC_CMD_MAX) return;
    McCmd c{};
    c.type = CMD_CIRCLE;
    c.x = cx; c.y = cy; c.w = r;
    c.p0 = stroke;
    c.color = color;
    L.cmds[L.count++] = c;
}

MC_API void mc_draw_arc(int s, float cx, float cy, float r, float a0, float sweep, unsigned int color, float width) {
    if (s < 0 || s > 2) return;
    McCmdList& L = g.lists[s];
    if (L.count >= MC_CMD_MAX) return;
    McCmd c{};
    c.type = CMD_ARC;
    c.x = cx; c.y = cy; c.w = r;
    c.p0 = a0; c.p1 = sweep; c.p2 = width;
    c.color = color;
    L.cmds[L.count++] = c;
}

MC_API void mc_draw_poly(int s, const float* pts, int n, unsigned int color, float width, int closed, int fill) {
    if (s < 0 || s > 2 || !pts || n < 2) return;
    McCmdList& L = g.lists[s];
    if (L.count >= MC_CMD_MAX || L.ptCount + 2 * n > MC_PT_MAX) return;
    McCmd c{};
    c.type = CMD_POLY;
    c.color = color;
    c.p0 = width;
    c.i0 = L.ptCount;
    c.i1 = n;
    c.i2 = closed;
    c.i3 = fill;
    memcpy(L.pts.data() + L.ptCount, pts, sizeof(float) * 2 * n);
    L.ptCount += 2 * n;
    L.cmds[L.count++] = c;
}

MC_API void mc_draw_svg_path(int s, const char* d, int dlen, float x, float y, float size,
                             unsigned int color, float stroke, int fill, int evenodd) {
    if (s < 0 || s > 2 || !d || dlen <= 0 || size <= 0.0f) return;
    McCmdList& L = g.lists[s];
    if (L.count >= MC_CMD_MAX || L.txtCount + dlen > MC_TXT_MAX) return;
    int off = L.txtCount;
    memcpy(L.txt.data() + off, d, (size_t)dlen);
    L.txtCount += dlen;
    McCmd c{};
    c.type = CMD_SVG_PATH;
    c.x = x; c.y = y; c.w = size; c.h = 16.0f;
    c.p0 = stroke;
    c.color = color;
    c.i0 = off; c.i1 = dlen;
    c.i2 = fill ? 1 : 0;
    c.i3 = evenodd ? 1 : 0;
    L.cmds[L.count++] = c;
}

MC_API void mc_draw_text(int s, const char* text, int len, float x, float y, float w, float h,
                         float size, int weight, unsigned int color, int flags, int fam) {
    if (s < 0 || s > 2 || !text || len <= 0) return;
    McCmdList& L = g.lists[s];
    if (L.count >= MC_CMD_MAX || L.txtCount + len > MC_TXT_MAX) return;
    int off = L.txtCount;
    memcpy(L.txt.data() + off, text, (size_t)len);
    L.txtCount += len;
    McCmd c{};
    c.type = CMD_TEXT;
    c.x = x; c.y = y; c.w = w; c.h = h;
    c.p0 = size;
    c.color = color;
    c.i0 = off; c.i1 = len;
    c.i2 = (flags & 0xFFFF) | ((fam & 0xF) << 16);
    c.i3 = weight;
    L.cmds[L.count++] = c;
}

MC_API float mc_text_width(const char* text, int len, float size, int weight, int fam) {
    if (!text || len <= 0 || !g.dw) return 0.0f;
    std::wstring w = mc_utf8_to_wide(text, len);
    return measure_width_w(w, fam, size, weight);
}

MC_API void mc_push_clip(int s, float x, float y, float w, float h) {
    if (s < 0 || s > 2) return;
    McCmdList& L = g.lists[s];
    if (L.count >= MC_CMD_MAX) return;
    McCmd c{};
    c.type = CMD_PUSHCLIP;
    c.x = x; c.y = y; c.w = w; c.h = h;
    L.cmds[L.count++] = c;
    L.clipPops++;
}

MC_API void mc_pop_clip(int s) {
    if (s < 0 || s > 2) return;
    McCmdList& L = g.lists[s];
    if (L.count >= MC_CMD_MAX || L.clipPops <= 0) return;
    McCmd c{};
    c.type = CMD_POPCLIP;
    L.cmds[L.count++] = c;
    L.clipPops--;
}
