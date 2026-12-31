"""PyCharm-style GitHub Releases auto-update engine for moJoJo.

Handles:
- Version parsing & comparison (YYYY.MM.N and legacy SemVer, plus pre-release tags)
- Depth-aware GitHub Releases JSON parsing (single release and release list)
- Trusted HTTPS URL validation & SHA256SUMS.txt verification
- Non-blocking background check, streaming download with byte progress,
  and detached Windows ZIP/MSI self-update with backup & rollback
"""

from std.collections import List
from src.core.paths import join, dir_name
from src.core.util import substr, str_find, str_find_from, str_strip, starts_with, split_lines, utf8_append
from src.platform import host

comptime GITHUB_OWNER = "ZHEEZL"
comptime GITHUB_REPO = "moJoJo"
comptime API_LATEST_URL = "https://api.github.com/repos/ZHEEZL/moJoJo/releases/latest"
comptime API_RELEASES_URL = "https://api.github.com/repos/ZHEEZL/moJoJo/releases?per_page=10"
comptime RELEASES_WEB_URL = "https://github.com/ZHEEZL/moJoJo/releases"

comptime UPD_CH_STABLE = 0
comptime UPD_CH_EAP = 1

comptime UPD_IDLE = 0
comptime UPD_CHECKING = 1
comptime UPD_AVAILABLE = 2
comptime UPD_DOWNLOADING_SUMS = 3
comptime UPD_DOWNLOADING = 4
comptime UPD_READY = 5
comptime UPD_ERROR = 6

# Poll events returned by UpdateManager.poll()
comptime UEV_NONE = 0
comptime UEV_PROGRESS = 1
comptime UEV_AVAILABLE = 2
comptime UEV_UP_TO_DATE = 3
comptime UEV_READY = 4
comptime UEV_READY_RESTART = 5
comptime UEV_ERROR = 6

# Auto-check interval: 6 hours in seconds
comptime AUTO_CHECK_INTERVAL_SEC = 21600


@fieldwise_init
struct ParsedVersion(Movable, Copyable, ImplicitlyCopyable):
    var valid: Bool
    var major: Int
    var minor: Int
    var patch: Int
    var pre: String


@fieldwise_init
struct ReleaseInfo(Movable, Copyable, ImplicitlyCopyable):
    var version: String
    var tag: String
    var title: String
    var notes: String
    var published_date: String
    var html_url: String
    var prerelease: Bool
    var zip_name: String
    var zip_url: String
    var zip_size: Int
    var msi_name: String
    var msi_url: String
    var msi_size: Int
    var sums_url: String


def empty_release() -> ReleaseInfo:
    return ReleaseInfo("", "", "", "", "", "", False, "", "", 0, "", "", 0, "")


def _is_digit(c: Int) -> Bool:
    return 48 <= c <= 57


def _is_hex(c: Int) -> Bool:
    return (48 <= c <= 57) or (65 <= c <= 70) or (97 <= c <= 102)


def _hex_val(c: Int) -> Int:
    if 48 <= c <= 57:
        return c - 48
    if 65 <= c <= 70:
        return c - 55
    if 97 <= c <= 102:
        return c - 87
    return -1


def _parse_uint(s: String) -> Tuple[Bool, Int]:
    var n = s.byte_length()
    if n <= 0 or n > 9:
        return (False, 0)
    var p = s.unsafe_ptr()
    var v = 0
    for i in range(n):
        var c = Int(p[i])
        if not _is_digit(c):
            return (False, 0)
        v = v * 10 + (c - 48)
    return (True, v)


def parse_version(raw: String) -> ParsedVersion:
    var s = str_strip(raw)
    if s.byte_length() == 0:
        return ParsedVersion(False, 0, 0, 0, "")
    var c0 = Int(s.unsafe_ptr()[0])
    if c0 == 118 or c0 == 86:  # 'v' or 'V'
        s = substr(s, 1, s.byte_length())
    var plus = str_find(s, "+")
    if plus >= 0:
        s = substr(s, 0, plus)
    var pre = String()
    var dash = str_find(s, "-")
    if dash >= 0:
        pre = substr(s, dash + 1, s.byte_length()).lower()
        s = substr(s, 0, dash)
    var d1 = str_find(s, ".")
    if d1 <= 0:
        return ParsedVersion(False, 0, 0, 0, "")
    var d2 = str_find_from(s, ".", d1 + 1)
    var s1 = substr(s, 0, d1)
    var s2 = substr(s, d1 + 1, d2 if d2 >= 0 else s.byte_length())
    var s3 = substr(s, d2 + 1, s.byte_length()) if d2 >= 0 else "0"
    if d2 >= 0 and str_find_from(s, ".", d2 + 1) >= 0:
        return ParsedVersion(False, 0, 0, 0, "")
    var p1 = _parse_uint(s1)
    var p2 = _parse_uint(s2)
    var p3 = _parse_uint(s3)
    if not p1[0] or not p2[0] or not p3[0]:
        return ParsedVersion(False, 0, 0, 0, "")
    return ParsedVersion(True, p1[1], p2[1], p3[1], pre)


def normalize_version_tag(tag: String) -> String:
    var s = str_strip(tag)
    if s.byte_length() > 1:
        var c0 = Int(s.unsafe_ptr()[0])
        if c0 == 118 or c0 == 86:
            return substr(s, 1, s.byte_length())
    return s


def compare_versions(a: String, b: String) -> Int:
    var pa = parse_version(a)
    var pb = parse_version(b)
    if not pa.valid or not pb.valid:
        return 0
    if pa.major != pb.major:
        return 1 if pa.major > pb.major else -1
    if pa.minor != pb.minor:
        return 1 if pa.minor > pb.minor else -1
    if pa.patch != pb.patch:
        return 1 if pa.patch > pb.patch else -1
    var a_rel = pa.pre.byte_length() == 0
    var b_rel = pb.pre.byte_length() == 0
    if a_rel and not b_rel:
        return 1
    if not a_rel and b_rel:
        return -1
    if pa.pre == pb.pre:
        return 0
    return 1 if pa.pre > pb.pre else -1


def is_newer_version(candidate: String, current: String) -> Bool:
    var pc = parse_version(candidate)
    var pv = parse_version(current)
    if not pc.valid or not pv.valid:
        return False
    return compare_versions(candidate, current) > 0


# ---------------------------------------------------------------------------
# Depth-aware JSON helpers for GitHub Releases API responses
# ---------------------------------------------------------------------------

def _skip_ws(s: String, start: Int) -> Int:
    var n = s.byte_length()
    var p = s.unsafe_ptr()
    var i = start
    while i < n:
        var c = Int(p[i])
        if c != 32 and c != 9 and c != 10 and c != 13:
            break
        i += 1
    return i


def _scan_json_string_end(s: String, quote_pos: Int) -> Int:
    # quote_pos points to opening '"'. Returns index of closing '"' or -1.
    var n = s.byte_length()
    var p = s.unsafe_ptr()
    var i = quote_pos + 1
    while i < n:
        var c = Int(p[i])
        if c == 92:  # '\'
            i += 2
            continue
        if c == 34:  # '"'
            return i
        i += 1
    return -1


def _scan_json_value_end(s: String, start: Int) -> Int:
    # Returns exclusive end index of a JSON value starting at `start`.
    var n = s.byte_length()
    var i = _skip_ws(s, start)
    if i >= n:
        return n
    var p = s.unsafe_ptr()
    var c0 = Int(p[i])
    if c0 == 34:  # string
        var e = _scan_json_string_end(s, i)
        return (e + 1) if e >= 0 else n
    if c0 == 123 or c0 == 91:  # '{' or '['
        var depth = 0
        while i < n:
            var c = Int(p[i])
            if c == 34:
                var e = _scan_json_string_end(s, i)
                if e < 0:
                    return n
                i = e + 1
                continue
            if c == 123 or c == 91:
                depth += 1
            elif c == 125 or c == 93:
                depth -= 1
                if depth == 0:
                    return i + 1
            i += 1
        return n
    # primitive (number, true, false, null)
    while i < n:
        var c = Int(p[i])
        if c == 44 or c == 125 or c == 93 or c == 32 or c == 9 or c == 10 or c == 13:
            break
        i += 1
    return i


def _json_unescape(raw: String) -> String:
    var n = raw.byte_length()
    var p = raw.unsafe_ptr()
    var out = String()
    var i = 0
    while i < n:
        var c = Int(p[i])
        if c == 92 and i + 1 < n:
            var nx = Int(p[i + 1])
            if nx == 34:
                out += "\""
                i += 2
            elif nx == 92:
                out += "\\"
                i += 2
            elif nx == 47:
                out += "/"
                i += 2
            elif nx == 110:  # 'n'
                out += "\n"
                i += 2
            elif nx == 114:  # 'r'
                i += 2
            elif nx == 116:  # 't'
                out += "\t"
                i += 2
            elif nx == 117 and i + 5 < n:  # \uXXXX
                var h0 = _hex_val(Int(p[i + 2]))
                var h1 = _hex_val(Int(p[i + 3]))
                var h2 = _hex_val(Int(p[i + 4]))
                var h3 = _hex_val(Int(p[i + 5]))
                if h0 >= 0 and h1 >= 0 and h2 >= 0 and h3 >= 0:
                    var cp = (h0 << 12) | (h1 << 8) | (h2 << 4) | h3
                    if cp >= 0x20 and not (0xD800 <= cp <= 0xDFFF):
                        out = utf8_append(out, cp)
                    elif cp == 10:
                        out += "\n"
                    i += 6
                else:
                    i += 2
            else:
                out += substr(raw, i + 1, i + 2)
                i += 2
        else:
            var j = i
            while j < n and Int(p[j]) != 92:
                j += 1
            out += substr(raw, i, j)
            i = j
    return out


def _json_top_raw(obj: String, key: String) -> String:
    # Returns raw JSON value for `key` at depth 1 of JSON object `obj`, or "".
    var n = obj.byte_length()
    var i = _skip_ws(obj, 0)
    if i >= n or Int(obj.unsafe_ptr()[i]) != 123:  # '{'
        return ""
    i += 1
    var p = obj.unsafe_ptr()
    while i < n:
        i = _skip_ws(obj, i)
        if i >= n or Int(p[i]) == 125:  # '}'
            break
        if Int(p[i]) == 44:  # ','
            i += 1
            continue
        if Int(p[i]) != 34:  # expected key string
            break
        var ke = _scan_json_string_end(obj, i)
        if ke < 0:
            break
        var kname = substr(obj, i + 1, ke)
        i = _skip_ws(obj, ke + 1)
        if i >= n or Int(p[i]) != 58:  # ':'
            break
        var vs = _skip_ws(obj, i + 1)
        var ve = _scan_json_value_end(obj, vs)
        if kname == key:
            return substr(obj, vs, ve)
        i = ve
    return ""


def _json_top_string(obj: String, key: String) -> String:
    var raw = _json_top_raw(obj, key)
    if raw.byte_length() >= 2 and Int(raw.unsafe_ptr()[0]) == 34:
        return _json_unescape(substr(raw, 1, raw.byte_length() - 1))
    return ""


def _json_top_bool(obj: String, key: String) -> Bool:
    return _json_top_raw(obj, key) == "true"


def _json_top_int(obj: String, key: String) -> Int:
    var raw = str_strip(_json_top_raw(obj, key))
    var parsed = _parse_uint(raw)
    return parsed[1] if parsed[0] else 0


def _json_array_objects(arr: String) -> List[String]:
    var out = List[String]()
    var n = arr.byte_length()
    var i = _skip_ws(arr, 0)
    if i >= n or Int(arr.unsafe_ptr()[i]) != 91:  # '['
        return out^
    i += 1
    var p = arr.unsafe_ptr()
    while i < n:
        i = _skip_ws(arr, i)
        if i >= n or Int(p[i]) == 93:  # ']'
            break
        if Int(p[i]) == 44:  # ','
            i += 1
            continue
        var ve = _scan_json_value_end(arr, i)
        if Int(p[i]) == 123:  # '{'
            out.append(substr(arr, i, ve))
        i = ve
    return out^


def is_trusted_download_url(url: String, allow_loopback: Bool = False) -> Bool:
    var u = str_strip(url)
    if u.byte_length() < 12:
        return False
    var p = u.unsafe_ptr()
    for i in range(u.byte_length()):
        var c = Int(p[i])
        if c <= 32 or c == 127:
            return False
    var low = u.lower()
    if allow_loopback:
        if starts_with(low, "http://127.0.0.1:") or starts_with(low, "http://localhost:"):
            return True
    if not starts_with(low, "https://"):
        return False
    var rest = substr(low, 8, low.byte_length())
    var slash = str_find(rest, "/")
    if slash <= 0:
        return False
    var h = substr(rest, 0, slash)
    var path = substr(rest, slash, rest.byte_length())
    if h == "github.com":
        return starts_with(path, "/" + GITHUB_OWNER.lower() + "/" + GITHUB_REPO.lower() + "/")
    if h == "objects.githubusercontent.com":
        return True
    if h == "release-assets.githubusercontent.com":
        return True
    if h == "github-releases.githubusercontent.com":
        return True
    return False


def parse_github_release(obj_json: String, allow_loopback: Bool = False) -> ReleaseInfo:
    var r = empty_release()
    var tag = _json_top_string(obj_json, "tag_name")
    if tag.byte_length() == 0:
        return r
    if _json_top_bool(obj_json, "draft"):
        return r
    var ver = normalize_version_tag(tag)
    if not parse_version(ver).valid:
        return r
    r.tag = tag
    r.version = ver
    r.title = _json_top_string(obj_json, "name")
    if r.title.byte_length() == 0:
        r.title = "moJoJo " + ver
    r.notes = _json_top_string(obj_json, "body")
    var pub = _json_top_string(obj_json, "published_at")
    r.published_date = substr(pub, 0, 10) if pub.byte_length() >= 10 else pub
    r.html_url = _json_top_string(obj_json, "html_url")
    if r.html_url.byte_length() == 0:
        r.html_url = RELEASES_WEB_URL + "/tag/" + tag
    r.prerelease = _json_top_bool(obj_json, "prerelease")

    var assets_raw = _json_top_raw(obj_json, "assets")
    var assets = _json_array_objects(assets_raw)
    for k in range(len(assets)):
        var a = assets[k]
        var aname = _json_top_string(a, "name")
        var aurl = _json_top_string(a, "browser_download_url")
        var asize = _json_top_int(a, "size")
        if aname.byte_length() == 0 or not is_trusted_download_url(aurl, allow_loopback):
            continue
        var alow = aname.lower()
        if alow == "sha256sums.txt":
            r.sums_url = aurl
        elif starts_with(alow, "mojojo-") and not starts_with(alow, "mojojo-host-"):
            if alow.endswith("-win-x64.zip") or (alow.endswith(".zip") and str_find(alow, "x64") >= 0):
                r.zip_name = aname
                r.zip_url = aurl
                r.zip_size = asize
            elif alow.endswith("-setup-x64.msi") or alow.endswith(".msi"):
                r.msi_name = aname
                r.msi_url = aurl
                r.msi_size = asize
    return r


def has_installable_asset(r: ReleaseInfo) -> Bool:
    return r.zip_url.byte_length() > 0 or r.msi_url.byte_length() > 0


def select_latest_release(
    payload: String,
    include_prerelease: Bool,
    allow_loopback: Bool = False,
) -> ReleaseInfo:
    var i = _skip_ws(payload, 0)
    if i >= payload.byte_length():
        return empty_release()
    var c0 = Int(payload.unsafe_ptr()[i])
    if c0 == 123:  # single release object
        var rel = parse_github_release(substr(payload, i, payload.byte_length()), allow_loopback)
        if rel.version.byte_length() == 0 or (rel.prerelease and not include_prerelease):
            return empty_release()
        if not has_installable_asset(rel):
            return empty_release()
        return rel
    if c0 == 91:  # array of release objects
        var items = _json_array_objects(substr(payload, i, payload.byte_length()))
        var best = empty_release()
        for k in range(len(items)):
            var rel = parse_github_release(items[k], allow_loopback)
            if rel.version.byte_length() == 0:
                continue
            if rel.prerelease and not include_prerelease:
                continue
            if not has_installable_asset(rel):
                continue
            if best.version.byte_length() == 0 or compare_versions(rel.version, best.version) > 0:
                best = rel
        return best
    return empty_release()


def find_sha256_for_asset(sums_text: String, asset_name: String) -> String:
    var want = asset_name.lower()
    var lines = split_lines(sums_text)
    for k in range(len(lines)):
        var line = str_strip(lines[k])
        if line.byte_length() < 66:
            continue
        var h = substr(line, 0, 64).lower()
        var ok = True
        var hp = h.unsafe_ptr()
        for j in range(64):
            if not _is_hex(Int(hp[j])):
                ok = False
                break
        if not ok:
            continue
        var rest = str_strip(substr(line, 64, line.byte_length()))
        if starts_with(rest, "*"):
            rest = str_strip(substr(rest, 1, rest.byte_length()))
        if starts_with(rest, "./") or starts_with(rest, ".\\"):
            rest = substr(rest, 2, rest.byte_length())
        if rest.lower() == want:
            return h
    return ""


def format_bytes(n: Int) -> String:
    if n < 0:
        return "?"
    if n < 1024:
        return String(n) + " B"
    if n < 1024 * 1024:
        return String(n // 1024) + " KB"
    var mb10 = (n * 10) // (1024 * 1024)
    return String(mb10 // 10) + "." + String(mb10 % 10) + " MB"


def format_release_notes_lines(notes: String, max_chars: Int = 64) -> List[String]:
    var out = List[String]()
    var raw = notes.replace("\r\n", "\n").replace("\r", "\n")
    var lines = split_lines(raw)
    var cap = max(24, max_chars)
    for k in range(len(lines)):
        var line = str_strip(lines[k])
        if line.byte_length() == 0:
            if len(out) > 0 and out[len(out) - 1].byte_length() > 0:
                out.append("")
            continue
        # Clean common Markdown headings / bold markers
        if starts_with(line, "### "):
            line = substr(line, 4, line.byte_length())
        elif starts_with(line, "## "):
            line = substr(line, 3, line.byte_length())
        elif starts_with(line, "# "):
            line = substr(line, 2, line.byte_length())
        if starts_with(line, "- ") or starts_with(line, "* "):
            line = "• " + substr(line, 2, line.byte_length())
        line = line.replace("**", "").replace("`", "")
        # Word-wrap long lines (ASCII/UTF-8 safe boundaries on spaces)
        while line.byte_length() > cap:
            var cut = cap
            while cut > 16 and Int(line.unsafe_ptr()[cut]) != 32:
                cut -= 1
            if cut <= 16:
                cut = cap
                while cut < line.byte_length() and (Int(line.unsafe_ptr()[cut]) & 192) == 128:
                    cut += 1
            out.append(str_strip(substr(line, 0, cut)))
            line = str_strip(substr(line, cut, line.byte_length()))
        if line.byte_length() > 0:
            out.append(line)
    if len(out) == 0:
        out.append("No release notes provided.")
    return out^


def is_dev_build_dir(exe_dir: String) -> Bool:
    if exe_dir.byte_length() == 0:
        return False
    var p1 = dir_name(exe_dir)
    if p1.byte_length() == 0:
        return False
    var p2 = dir_name(p1)
    if p2.byte_length() == 0:
        return False
    return host.fs_exists(join(join(p2, "src"), "main.mojo"))


def needs_elevation(install_dir: String) -> Bool:
    var probe = join(install_dir, ".mojojo_update_probe.tmp")
    if host.fs_write(probe, "ok"):
        _ = host.fs_remove(probe)
        return False
    return True


def _updater_script_source() -> String:
    return (
        "param(\n"
        "    [int]$ParentPid,\n"
        "    [string]$Mode,\n"
        "    [string]$PackagePath,\n"
        "    [string]$InstallDir,\n"
        "    [string]$MarkerPath,\n"
        "    [string]$OldVersion,\n"
        "    [string]$NewVersion,\n"
        "    [string]$ExeName = 'moJoJo.exe'\n"
        ")\n"
        "$ErrorActionPreference = 'Stop'\n"
        "function Show-UpdateError([string]$Msg) {\n"
        "    try {\n"
        "        Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue\n"
        "        [System.Windows.Forms.MessageBox]::Show($Msg, 'moJoJo Update Failed', 'OK', 'Error') | Out-Null\n"
        "    } catch {}\n"
        "}\n"
        "for ($i = 0; $i -lt 150; $i++) {\n"
        "    $proc = Get-Process -Id $ParentPid -ErrorAction SilentlyContinue\n"
        "    if (-not $proc) { break }\n"
        "    Start-Sleep -Milliseconds 200\n"
        "}\n"
        "Start-Sleep -Milliseconds 400\n"
        "$workDir = Split-Path -Parent $PackagePath\n"
        "$staged = Join-Path $workDir 'staged'\n"
        "$backup = Join-Path $workDir 'backup'\n"
        "try {\n"
        "    if ($Mode -eq 'msi') {\n"
        "        $p = Start-Process -FilePath 'msiexec.exe' -ArgumentList @('/i', $PackagePath, '/qb', '/norestart') -Wait -PassThru\n"
        "        if ($p.ExitCode -ne 0 -and $p.ExitCode -ne 3010) {\n"
        "            throw \"Windows Installer exited with code $($p.ExitCode).\"\n"
        "        }\n"
        "        Remove-Item -LiteralPath $PackagePath -Force -ErrorAction SilentlyContinue\n"
        "    } else {\n"
        "        if (Test-Path -LiteralPath $staged) { Remove-Item -LiteralPath $staged -Recurse -Force }\n"
        "        if (Test-Path -LiteralPath $backup) { Remove-Item -LiteralPath $backup -Recurse -Force }\n"
        "        New-Item -ItemType Directory -Force -Path $staged, $backup | Out-Null\n"
        "        Add-Type -AssemblyName System.IO.Compression.FileSystem\n"
        "        $stagedFull = [System.IO.Path]::GetFullPath($staged)\n"
        "        if (-not $stagedFull.EndsWith('\\')) { $stagedFull += '\\' }\n"
        "        $zip = [System.IO.Compression.ZipFile]::OpenRead($PackagePath)\n"
        "        try {\n"
        "            foreach ($entry in $zip.Entries) {\n"
        "                if ([string]::IsNullOrEmpty($entry.FullName)) { continue }\n"
        "                $dest = [System.IO.Path]::GetFullPath((Join-Path $staged $entry.FullName))\n"
        "                if (-not $dest.StartsWith($stagedFull, [System.StringComparison]::OrdinalIgnoreCase)) {\n"
        "                    throw \"Unsafe archive entry: $($entry.FullName)\"\n"
        "                }\n"
        "                if ($entry.FullName.EndsWith('/') -or $entry.FullName.EndsWith('\\')) {\n"
        "                    New-Item -ItemType Directory -Force -Path $dest | Out-Null\n"
        "                } else {\n"
        "                    $parent = Split-Path -Parent $dest\n"
        "                    if ($parent) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }\n"
        "                    [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $dest, $true)\n"
        "                }\n"
        "            }\n"
        "        } finally { $zip.Dispose() }\n"
        "        if (-not (Test-Path -LiteralPath (Join-Path $staged $ExeName)) -or -not (Test-Path -LiteralPath (Join-Path $staged 'mojojo_host.dll'))) {\n"
        "            throw 'Update archive is missing moJoJo.exe or mojojo_host.dll.'\n"
        "        }\n"
        "        $files = Get-ChildItem -LiteralPath $staged -Recurse -File\n"
        "        $backedUp = @()\n"
        "        try {\n"
        "            foreach ($f in $files) {\n"
        "                $rel = $f.FullName.Substring($stagedFull.Length)\n"
        "                $dst = Join-Path $InstallDir $rel\n"
        "                if (Test-Path -LiteralPath $dst) {\n"
        "                    $bak = Join-Path $backup $rel\n"
        "                    $bakDir = Split-Path -Parent $bak\n"
        "                    if ($bakDir) { New-Item -ItemType Directory -Force -Path $bakDir | Out-Null }\n"
        "                    Copy-Item -LiteralPath $dst -Destination $bak -Force\n"
        "                    $backedUp += $rel\n"
        "                }\n"
        "            }\n"
        "            foreach ($f in $files) {\n"
        "                $rel = $f.FullName.Substring($stagedFull.Length)\n"
        "                $dst = Join-Path $InstallDir $rel\n"
        "                $dstDir = Split-Path -Parent $dst\n"
        "                if ($dstDir) { New-Item -ItemType Directory -Force -Path $dstDir | Out-Null }\n"
        "                $copied = $false\n"
        "                for ($try = 0; $try -lt 5; $try++) {\n"
        "                    try {\n"
        "                        Copy-Item -LiteralPath $f.FullName -Destination $dst -Force\n"
        "                        $copied = $true\n"
        "                        break\n"
        "                    } catch {\n"
        "                        Start-Sleep -Milliseconds 300\n"
        "                    }\n"
        "                }\n"
        "                if (-not $copied) { throw \"Failed to replace $rel\" }\n"
        "            }\n"
        "        } catch {\n"
        "            foreach ($rel in $backedUp) {\n"
        "                $bak = Join-Path $backup $rel\n"
        "                $dst = Join-Path $InstallDir $rel\n"
        "                if (Test-Path -LiteralPath $bak) {\n"
        "                    Copy-Item -LiteralPath $bak -Destination $dst -Force -ErrorAction SilentlyContinue\n"
        "                }\n"
        "            }\n"
        "            throw\n"
        "        }\n"
        "        Remove-Item -LiteralPath $staged, $backup, $PackagePath -Recurse -Force -ErrorAction SilentlyContinue\n"
        "    }\n"
        "    if ($MarkerPath) {\n"
        "        $mDir = Split-Path -Parent $MarkerPath\n"
        "        if ($mDir) { New-Item -ItemType Directory -Force -Path $mDir | Out-Null }\n"
        "        Set-Content -LiteralPath $MarkerPath -Value \"$OldVersion|$NewVersion\" -Encoding UTF8\n"
        "    }\n"
        "    $exePath = Join-Path $InstallDir $ExeName\n"
        "    if (Test-Path -LiteralPath $exePath) {\n"
        "        Start-Process -FilePath $exePath -WorkingDirectory $InstallDir\n"
        "    }\n"
        "} catch {\n"
        "    Show-UpdateError \"Failed to update moJoJo to ${NewVersion}: $($_.Exception.Message)\"\n"
        "    exit 1\n"
        "}\n"
    )


def write_updater_script(script_path: String) -> Bool:
    return host.fs_write(script_path, _updater_script_source())


def _ps_quote(s: String) -> String:
    return "\"" + s.replace("\"", "`\"") + "\""


def launch_detached_updater(
    mode: String,
    package_path: String,
    install_dir: String,
    marker_path: String,
    old_version: String,
    new_version: String,
) -> Bool:
    var updates_root = join(host.fs_local_data_dir(), "updates")
    var script_path = join(updates_root, "apply_update.ps1")
    if not write_updater_script(script_path):
        return False
    var ps = host.which("powershell.exe")
    if ps.byte_length() == 0:
        ps = "C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe"
    var args = (
        "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "
        + _ps_quote(script_path)
        + " -ParentPid "
        + String(host.get_pid())
        + " -Mode "
        + _ps_quote(mode)
        + " -PackagePath "
        + _ps_quote(package_path)
        + " -InstallDir "
        + _ps_quote(install_dir)
        + " -MarkerPath "
        + _ps_quote(marker_path)
        + " -OldVersion "
        + _ps_quote(old_version)
        + " -NewVersion "
        + _ps_quote(new_version)
    )
    var elevate = (mode != "msi") and needs_elevation(install_dir)
    return host.proc_start_detached(ps, args, updates_root, elevate)


struct UpdateManager(Movable, Copyable):
    var state: Int
    var http_id: Int
    var manual_check: Bool
    var auto_restart_after_download: Bool
    var include_prerelease: Bool
    var allow_loopback: Bool
    var downloaded: Int
    var total: Int
    var expected_sha256: String
    var actual_sha256: String
    var package_path: String
    var use_msi: Bool
    var error_msg: String
    var etag: String
    var release: ReleaseInfo
    var checked_once: Bool

    def __init__(out self):
        self.state = UPD_IDLE
        self.http_id = 0
        self.manual_check = False
        self.auto_restart_after_download = False
        self.include_prerelease = False
        self.allow_loopback = False
        self.downloaded = 0
        self.total = -1
        self.expected_sha256 = ""
        self.actual_sha256 = ""
        self.package_path = ""
        self.use_msi = False
        self.error_msg = ""
        self.etag = ""
        self.release = empty_release()
        self.checked_once = False

    def is_busy(self) -> Bool:
        return (
            self.state == UPD_CHECKING
            or self.state == UPD_DOWNLOADING_SUMS
            or self.state == UPD_DOWNLOADING
        )

    def has_update(self) -> Bool:
        return (
            self.release.version.byte_length() > 0
            and (
                self.state == UPD_AVAILABLE
                or self.state == UPD_DOWNLOADING_SUMS
                or self.state == UPD_DOWNLOADING
                or self.state == UPD_READY
            )
        )

    def selected_asset_name(self) -> String:
        if self.use_msi and self.release.msi_name.byte_length() > 0:
            return self.release.msi_name
        return self.release.zip_name

    def selected_asset_url(self) -> String:
        if self.use_msi and self.release.msi_url.byte_length() > 0:
            return self.release.msi_url
        return self.release.zip_url

    def selected_asset_size(self) -> Int:
        if self.use_msi and self.release.msi_size > 0:
            return self.release.msi_size
        return self.release.zip_size

    def progress_percent(self) -> Int:
        var tot = self.total if self.total > 0 else self.selected_asset_size()
        if tot <= 0 or self.downloaded <= 0:
            return 0
        var pct = (self.downloaded * 100) // tot
        return 100 if pct > 100 else pct

    def _close_http(mut self):
        if self.http_id > 0:
            host.http_close(self.http_id)
            self.http_id = 0

    def close(mut self):
        self._close_http()

    def cancel_download(mut self):
        if self.state == UPD_DOWNLOADING_SUMS or self.state == UPD_DOWNLOADING:
            self._close_http()
            if self.package_path.byte_length() > 0:
                _ = host.fs_remove(self.package_path)
            self.downloaded = 0
            self.total = -1
            self.auto_restart_after_download = False
            self.state = UPD_AVAILABLE if self.release.version.byte_length() > 0 else UPD_IDLE

    def start_check(
        mut self,
        current_version: String,
        channel: Int,
        saved_etag: String,
        manual: Bool,
    ) -> Bool:
        if self.is_busy():
            return False
        self._close_http()
        self.manual_check = manual
        self.include_prerelease = channel == UPD_CH_EAP
        self.error_msg = ""
        self.downloaded = 0
        self.total = -1

        var override_url = str_strip(host.getenv("MOJOJO_UPDATE_API"))
        self.allow_loopback = override_url.byte_length() > 0
        var url = override_url if override_url.byte_length() > 0 else (
            API_RELEASES_URL if self.include_prerelease else API_LATEST_URL
        )
        var headers = (
            "User-Agent: moJoJo/" + current_version + "\r\n"
            + "Accept: application/vnd.github+json\r\n"
            + "X-GitHub-Api-Version: 2022-11-28\r\n"
        )
        # On manual checks skip ETag so we always refresh release metadata/notes.
        if not manual and saved_etag.byte_length() > 0:
            headers += "If-None-Match: " + saved_etag + "\r\n"
        var id = host.http_start(url, headers, "")
        if id <= 0:
            self.state = UPD_ERROR
            self.error_msg = "Failed to start update check."
            return False
        self.http_id = id
        self.state = UPD_CHECKING
        self.checked_once = True
        return True

    def start_download(mut self, current_version: String, auto_restart: Bool) -> Bool:
        if self.release.version.byte_length() == 0 or not has_installable_asset(self.release):
            self.state = UPD_ERROR
            self.error_msg = "No Windows x64 update package found in this release."
            return False
        if self.state == UPD_READY and host.fs_exists(self.package_path):
            self.auto_restart_after_download = auto_restart
            return True
        self._close_http()
        self.use_msi = host.is_msi_install() and self.release.msi_url.byte_length() > 0
        if not self.use_msi and self.release.zip_url.byte_length() == 0:
            self.use_msi = self.release.msi_url.byte_length() > 0
        if self.release.sums_url.byte_length() == 0:
            self.state = UPD_ERROR
            self.error_msg = "Release is missing SHA256SUMS.txt; automatic update cancelled for safety."
            return False
        if not is_trusted_download_url(self.selected_asset_url(), self.allow_loopback):
            self.state = UPD_ERROR
            self.error_msg = "Untrusted update download URL."
            return False
        self.auto_restart_after_download = auto_restart
        self.error_msg = ""
        self.downloaded = 0
        self.total = self.selected_asset_size()
        self.expected_sha256 = ""
        self.actual_sha256 = ""
        var headers = "User-Agent: moJoJo/" + current_version + "\r\n"
        var id = host.http_start(self.release.sums_url, headers, "")
        if id <= 0:
            self.state = UPD_ERROR
            self.error_msg = "Failed to download SHA256SUMS.txt."
            return False
        self.http_id = id
        self.state = UPD_DOWNLOADING_SUMS
        return True

    def _begin_asset_download(mut self, current_version: String) -> Bool:
        var ver_dir = join(join(host.fs_local_data_dir(), "updates"), self.release.version)
        self.package_path = join(ver_dir, self.selected_asset_name())
        var headers = "User-Agent: moJoJo/" + current_version + "\r\n"
        var id = host.http_start(self.selected_asset_url(), headers, self.package_path)
        if id <= 0:
            self.state = UPD_ERROR
            self.error_msg = "Failed to start package download."
            return False
        self.http_id = id
        self.downloaded = 0
        self.total = self.selected_asset_size()
        self.state = UPD_DOWNLOADING
        return True

    def poll(
        mut self,
        current_version: String,
        ignored_version: String,
        auto_download: Bool,
    ) -> Int:
        if self.http_id <= 0 or not self.is_busy():
            return UEV_NONE
        var st = host.http_status(self.http_id)
        var hstate = st[0]
        var code = st[1]
        var dl = st[2]
        var tot = st[3]
        var werr = st[4]

        if hstate == 0:
            if self.state == UPD_DOWNLOADING and (dl != self.downloaded or (tot > 0 and tot != self.total)):
                self.downloaded = dl
                if tot > 0:
                    self.total = tot
                return UEV_PROGRESS
            return UEV_NONE

        if hstate == 3:
            self._close_http()
            self.state = UPD_AVAILABLE if self.release.version.byte_length() > 0 else UPD_IDLE
            return UEV_NONE

        if hstate == 2:
            self._close_http()
            self.state = UPD_ERROR
            self.error_msg = "Network error while contacting GitHub (code " + String(werr) + ")."
            return UEV_ERROR

        # hstate == 1 (completed)
        if self.state == UPD_CHECKING:
            var body = host.http_read_body(self.http_id)
            var new_etag = host.http_read_etag(self.http_id)
            self._close_http()
            if code == 304:
                self.state = UPD_IDLE
                return UEV_UP_TO_DATE
            if code == 403 or code == 429:
                self.state = UPD_ERROR
                self.error_msg = "GitHub API rate limit reached. Try again later."
                return UEV_ERROR
            if code == 404:
                self.state = UPD_IDLE
                return UEV_UP_TO_DATE
            if code < 200 or code >= 300:
                self.state = UPD_ERROR
                self.error_msg = "GitHub API returned HTTP " + String(code) + "."
                return UEV_ERROR
            if new_etag.byte_length() > 0:
                self.etag = new_etag
            var rel = select_latest_release(body, self.include_prerelease, self.allow_loopback)
            if rel.version.byte_length() == 0 or not is_newer_version(rel.version, current_version):
                self.state = UPD_IDLE
                return UEV_UP_TO_DATE
            if not self.manual_check and ignored_version.byte_length() > 0 and rel.version == ignored_version:
                self.state = UPD_IDLE
                return UEV_NONE
            self.release = rel
            self.state = UPD_AVAILABLE
            if auto_download and not self.manual_check:
                _ = self.start_download(current_version, False)
            return UEV_AVAILABLE

        if self.state == UPD_DOWNLOADING_SUMS:
            var sums = host.http_read_body(self.http_id)
            self._close_http()
            if code < 200 or code >= 300:
                self.state = UPD_ERROR
                self.error_msg = "Failed to download SHA256SUMS.txt (HTTP " + String(code) + ")."
                return UEV_ERROR
            var expected = find_sha256_for_asset(sums, self.selected_asset_name())
            if expected.byte_length() != 64:
                self.state = UPD_ERROR
                self.error_msg = "Checksum entry for " + self.selected_asset_name() + " not found in SHA256SUMS.txt."
                return UEV_ERROR
            self.expected_sha256 = expected
            if not self._begin_asset_download(current_version):
                return UEV_ERROR
            return UEV_PROGRESS

        if self.state == UPD_DOWNLOADING:
            var sha = host.http_read_sha256(self.http_id)
            self.downloaded = dl
            if tot > 0:
                self.total = tot
            self._close_http()
            if code < 200 or code >= 300:
                _ = host.fs_remove(self.package_path)
                self.state = UPD_ERROR
                self.error_msg = "Download failed (HTTP " + String(code) + ")."
                return UEV_ERROR
            self.actual_sha256 = sha.lower()
            if self.actual_sha256 != self.expected_sha256:
                _ = host.fs_remove(self.package_path)
                self.state = UPD_ERROR
                self.error_msg = "SHA-256 verification failed. Downloaded file was deleted."
                return UEV_ERROR
            self.state = UPD_READY
            if self.auto_restart_after_download:
                self.auto_restart_after_download = False
                return UEV_READY_RESTART
            return UEV_READY

        return UEV_NONE
