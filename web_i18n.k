namespace web_i18n;
import std;
import .internal.web_i18n_core;

struct LocaleChoice {
    ok:            bool = false,
    rc:            i64  = 0,
    score:         i64  = 0,
    used_fallback: bool = false,
    exact_match:   bool = false,
}

inline fn i18n_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "empty_supported_or_default_locale"; }
    if rc == 2 { return "invalid_quality_value"; }
    return "unknown_i18n_error";
}

fn choose_locale(
    accept_lang: const u8[:],
    supported:   const u8[:],
    default_loc: const u8[:],
    out:         u8[>..]&,
) -> LocaleChoice {
    if supported.len == 0 || default_loc.len == 0 {
        return LocaleChoice { ok: false, rc: 1, .. };
    }
    var best_score: i64 = -1;
    var best_exact = false;
    var best_s: i64 = 0;
    var best_e: i64 = 0;

    var start: i64 = 0;
    for i in 0..accept_lang.len + 1 {
        if i == accept_lang.len || accept_lang[i] == 44 {
            var l = start;
            var r = i;
            while l < r && accept_lang[l] == 32 { l += 1; }
            while r > l && r > 0 && r <= accept_lang.len && accept_lang[r - 1] == 32 { r -= 1; }
            if r > l {
                var semi = r;
                for j in l..r { if accept_lang[j] == 59 { semi = j; break; } }
                let tag = web_i18n_core::_k_sub(accept_lang[..], l, semi);
                var q: i64 = 1000;
                if semi < r {
                    q = web_i18n_core::parse_q_part(web_i18n_core::_k_sub(accept_lang[..], semi + 1, r));
                    if q < 0 {
                        return LocaleChoice { ok: false, rc: 2, .. };
                    }
                }
                if q == 0 {
                    // explicitly excluded by client
                } else {
                    var ms: i64 = 0;
                    var me: i64 = 0;
                    let kind = web_i18n_core::match_supported(supported, tag, ms, me);
                    if kind > 0 {
                        let score = q * 2 + (if kind == 2 { 1 } else { 0 });
                        if score > best_score {
                            best_score = score;
                            best_exact = kind == 2;
                            best_s = ms;
                            best_e = me;
                        }
                    }
                }
            }
            start = i + 1;
        }
    }

    out.clear();
    if best_score < 0 {
        out.append(default_loc);
        return LocaleChoice { ok: true, rc: 0, score: 0, used_fallback: true, exact_match: false };
    }
    out.append(web_i18n_core::_k_sub(supported[..], best_s, best_e));
    return LocaleChoice { ok: true, rc: 0, score: best_score, used_fallback: false, exact_match: best_exact };
}
