"""Automated unit tests for moJoJo PyCharm-style GitHub auto-updater."""

from std.collections import List
from std.testing import assert_equal, assert_true, assert_false
from src.core.util import str_find
from src.core.update import (
    parse_version,
    normalize_version_tag,
    compare_versions,
    is_newer_version,
    is_trusted_download_url,
    parse_github_release,
    select_latest_release,
    find_sha256_for_asset,
    format_bytes,
    format_release_notes_lines,
)
from src.language.palette import build_palette, settings_pages, SEARCH_ACTIONS, SEARCH_ALL
from src.language.index import Symbol
from src.ui.i18n import russian_catalog
from src.ui.model import A_SETTINGS, A_UPDATE_CHECK, Tab


def test_version_comparison() raises:
    var p = parse_version("2026.12.1")
    assert_true(p.valid)
    assert_equal(p.major, 2026)
    assert_equal(p.minor, 12)
    assert_equal(p.patch, 1)
    assert_equal(p.pre, "")

    assert_equal(normalize_version_tag("v2026.12.2"), "2026.12.2")
    assert_equal(normalize_version_tag("2026.12.2"), "2026.12.2")

    assert_true(is_newer_version("2026.12.2", "2026.12.1"))
    assert_true(is_newer_version("2027.01.1", "2026.12.99"))
    assert_true(is_newer_version("2026.12.1", "1.1.0"))
    assert_true(is_newer_version("2026.12.1", "v1.0.1"))
    assert_true(is_newer_version("2026.12.2", "2026.12.2-rc1"))
    assert_false(is_newer_version("2026.12.1", "2026.12.1"))
    assert_false(is_newer_version("v2026.12.1", "2026.12.1"))
    assert_false(is_newer_version("1.1.0", "2026.12.1"))
    assert_false(is_newer_version("2026.12.2-rc1", "2026.12.2"))
    assert_false(is_newer_version("not-a-version", "2026.12.1"))
    assert_equal(compare_versions("2026.01.1", "2026.1.1"), 0)


def test_trusted_urls() raises:
    assert_true(is_trusted_download_url("https://github.com/ZHEEZL/moJoJo/releases/download/2026.12.2/moJoJo-2026.12.2-win-x64.zip"))
    assert_true(is_trusted_download_url("https://objects.githubusercontent.com/github-production-release-asset-123/file.zip"))
    assert_true(is_trusted_download_url("https://release-assets.githubusercontent.com/path/asset.msi"))
    assert_false(is_trusted_download_url("http://github.com/ZHEEZL/moJoJo/releases/download/2026.12.2/file.zip"))
    assert_false(is_trusted_download_url("https://github.com/other/repo/releases/download/2026.12.2/file.zip"))
    assert_false(is_trusted_download_url("https://github.com.evil.com/ZHEEZL/moJoJo/file.zip"))
    assert_false(is_trusted_download_url("http://127.0.0.1:8080/moJoJo.zip", False))
    assert_true(is_trusted_download_url("http://127.0.0.1:8080/moJoJo.zip", True))


def test_github_json_parsing() raises:
    # Includes nested author/uploader objects with conflicting "name"/"html_url" keys.
    var latest_json = (
        '{'
        '"author": {"name": "WrongAuthorName", "html_url": "https://github.com/ZHEEZL"},'
        '"tag_name": "2026.12.2",'
        '"name": "moJoJo 2026.12.2",'
        '"draft": false,'
        '"prerelease": false,'
        '"published_at": "2026-12-31T18:00:00Z",'
        '"html_url": "https://github.com/ZHEEZL/moJoJo/releases/tag/2026.12.2",'
        '"body": "## Highlights\\r\\n- **Auto-update** \\u041f\\u0440\\u0438\\u0432\\u0435\\u0442\\n- Fixed \\"quotes\\"",'
        '"assets": ['
        '  {"uploader": {"name": "bot"}, "name": "mojojo-host-2026.12.2-win-x64.zip", "size": 500000, "browser_download_url": "https://github.com/ZHEEZL/moJoJo/releases/download/2026.12.2/mojojo-host-2026.12.2-win-x64.zip"},'
        '  {"uploader": {"name": "bot"}, "name": "moJoJo-2026.12.2-win-x64.zip", "size": 7800000, "browser_download_url": "https://github.com/ZHEEZL/moJoJo/releases/download/2026.12.2/moJoJo-2026.12.2-win-x64.zip"},'
        '  {"name": "moJoJo-2026.12.2-Setup-x64.msi", "size": 8100000, "browser_download_url": "https://github.com/ZHEEZL/moJoJo/releases/download/2026.12.2/moJoJo-2026.12.2-Setup-x64.msi"},'
        '  {"name": "SHA256SUMS.txt", "size": 180, "browser_download_url": "https://github.com/ZHEEZL/moJoJo/releases/download/2026.12.2/SHA256SUMS.txt"}'
        ']'
        '}'
    )
    var rel = parse_github_release(latest_json)
    assert_equal(rel.version, "2026.12.2")
    assert_equal(rel.title, "moJoJo 2026.12.2")
    assert_equal(rel.published_date, "2026-12-31")
    assert_equal(rel.html_url, "https://github.com/ZHEEZL/moJoJo/releases/tag/2026.12.2")
    assert_equal(rel.zip_name, "moJoJo-2026.12.2-win-x64.zip")
    assert_equal(rel.zip_size, 7800000)
    assert_equal(rel.msi_name, "moJoJo-2026.12.2-Setup-x64.msi")
    assert_equal(rel.msi_size, 8100000)
    assert_true(rel.sums_url.endswith("SHA256SUMS.txt"))
    assert_true(str_find(rel.notes, "Привет") >= 0)
    assert_true(str_find(rel.notes, '"quotes"') >= 0)

    # Release list filtering: skip draft, respect include_prerelease flag
    var list_json = (
        '['
        '  {"tag_name": "2027.01.9", "draft": true, "prerelease": false, "assets": [{"name": "moJoJo-2027.01.9-win-x64.zip", "size": 100, "browser_download_url": "https://github.com/ZHEEZL/moJoJo/releases/download/2027.01.9/moJoJo-2027.01.9-win-x64.zip"}]},'
        '  {"tag_name": "2027.01.1-rc1", "draft": false, "prerelease": true, "assets": [{"name": "moJoJo-2027.01.1-rc1-win-x64.zip", "size": 100, "browser_download_url": "https://github.com/ZHEEZL/moJoJo/releases/download/2027.01.1-rc1/moJoJo-2027.01.1-rc1-win-x64.zip"}]},'
        '  {"tag_name": "2026.12.2", "draft": false, "prerelease": false, "assets": [{"name": "moJoJo-2026.12.2-win-x64.zip", "size": 100, "browser_download_url": "https://github.com/ZHEEZL/moJoJo/releases/download/2026.12.2/moJoJo-2026.12.2-win-x64.zip"}]}'
        ']'
    )
    var stable = select_latest_release(list_json, False)
    assert_equal(stable.version, "2026.12.2")
    var eap = select_latest_release(list_json, True)
    assert_equal(eap.version, "2027.01.1-rc1")
    assert_true(eap.prerelease)


def test_sha256_and_formatting() raises:
    var h1 = "75373c5d5d467d1e567abb844936a3ca09d07205af68cb203ee8055ee9a60e8f"
    var h2 = "abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789"
    var sums = (
        h1 + "  moJoJo-2026.12.2-win-x64.zip\r\n"
        + h2.upper() + " *./moJoJo-2026.12.2-Setup-x64.msi\n"
        + "not-a-hash  broken.zip\n"
    )
    assert_equal(find_sha256_for_asset(sums, "moJoJo-2026.12.2-win-x64.zip"), h1)
    assert_equal(find_sha256_for_asset(sums, "MOJOJO-2026.12.2-SETUP-X64.MSI"), h2)
    assert_equal(find_sha256_for_asset(sums, "broken.zip"), "")
    assert_equal(find_sha256_for_asset(sums, "missing.zip"), "")

    assert_equal(format_bytes(512), "512 B")
    assert_equal(format_bytes(4096), "4 KB")
    assert_equal(format_bytes(7841442), "7.4 MB")

    var lines = format_release_notes_lines("## Changes\n- Added **auto-update**", 40)
    assert_equal(lines[0], "Changes")
    assert_equal(lines[1], "• Added auto-update")


def test_palette_and_i18n() raises:
    var ru = russian_catalog()
    assert_equal(ru["Updates"], "Обновления")
    assert_equal(ru["Check for Updates..."], "Проверить обновления...")
    assert_equal(ru["Update and Restart"], "Обновить и перезапустить")

    var tabs = List[Tab]()
    var files = List[String]()
    var syms = List[Symbol]()
    var upd_page = build_palette("/обновления", tabs, files, syms, False, False, 14, SEARCH_ALL, True, ru)
    assert_true(len(upd_page) > 0)
    assert_equal(upd_page[0].action, A_SETTINGS)
    assert_equal(settings_pages()[upd_page[0].arg - 1], "Updates")

    var chk = build_palette("Проверить обновления", tabs, files, syms, False, False, 14, SEARCH_ACTIONS, True, ru)
    assert_true(len(chk) > 0)
    assert_equal(chk[0].action, A_UPDATE_CHECK)


def main() raises:
    test_version_comparison()
    test_trusted_urls()
    test_github_json_parsing()
    test_sha256_and_formatting()
    test_palette_and_i18n()
    print("PASS test_update")
