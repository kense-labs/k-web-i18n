import std;
import web_i18n from "..";

fn main() {
    // 01: q-weighted selection, primary subtag fallback, q=0 exclusion
    var loc: u8[>..] = [];
    let r1 = web_i18n::choose_locale("fr-FR;q=0.5, zh-Hans;q=0.9", "en-US,zh-CN,fr-FR", "en-US", loc);
    assert(r1.ok && !r1.used_fallback && !r1.exact_match && loc[..] == "zh-CN");
    let r2 = web_i18n::choose_locale("zh-CN;q=0, en-US;q=0.8", "en-US,zh-CN", "zh-CN", loc);
    assert(r2.ok && r2.exact_match && loc[..] == "en-US");
    let r3 = web_i18n::choose_locale("de-DE", "en-US,zh-CN", "en-US", loc);
    assert(r3.ok && r3.used_fallback && loc[..] == "en-US");

    // 02: diagnostics for empty supported and bad q value
    var keep = str("keep");
    let e1 = web_i18n::choose_locale("en", "", "en", keep);
    assert(!e1.ok && e1.rc == 1 && web_i18n::i18n_diagnostic(e1.rc) == "empty_supported_or_default_locale" && keep[..] == "keep");
    let e2 = web_i18n::choose_locale("en;q=bad", "en", "en", keep);
    assert(!e2.ok && e2.rc == 2 && web_i18n::i18n_diagnostic(e2.rc) == "invalid_quality_value");

    // 03: isolated replay
    let r4 = web_i18n::choose_locale("en-US", "en-US,ja-JP", "ja-JP", loc);
    assert(r4.ok && r4.exact_match && loc[..] == "en-US");
    // diagnostic coverage
    assert(web_i18n::i18n_diagnostic(0) == "ok");
    assert(web_i18n::i18n_diagnostic(1) == "empty_supported_or_default_locale");
    assert(web_i18n::i18n_diagnostic(2) == "invalid_quality_value");
    assert(web_i18n::i18n_diagnostic(99) == "unknown_i18n_error");
    assert(web_i18n::i18n_diagnostic(-1) == "unknown_i18n_error");
    // edge coverage
    let r5 = web_i18n::choose_locale("en", "en,fr", "fr", loc);
    assert(r5.ok && r5.exact_match && loc[..] == "en");
    print("E2E OK");
}
