namespace web_i18n_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn lower_eq(a: const u8[:], b: const u8[:]) -> bool {
    if a.len != b.len { return false; }
    for i in a.len {
        var x = a[i]; var y = b[i];
        if x >= 65 && x <= 90 { x += 32; }
        if y >= 65 && y <= 90 { y += 32; }
        if x != y { return false; }
    }
    return true;
}

inline fn primary_subtag(tag: const u8[:]) -> const u8[:] {
    for i in tag.len {
        if tag[i] == 45 { return tag[..i]; } // '-'
    }
    return tag;
}

// Returns match quality: 2=exact, 1=primary fallback, 0=none
inline fn match_supported(supported: const u8[:], want: const u8[:], ms: i64&, me: i64&) -> i64 {
    var best_kind: i64 = 0;
    let want_p = primary_subtag(want);
    var start: i64 = 0;
    for i in 0..supported.len + 1 {
        if i == supported.len || supported[i] == 44 {
            let cand = _k_sub(supported[..], start, i);
            if cand.len > 0 {
                if lower_eq(cand, want) {
                    ms = start; me = i; return 2;
                }
                if best_kind < 1 && lower_eq(primary_subtag(cand), want_p) {
                    best_kind = 1; ms = start; me = i;
                }
            }
            start = i + 1;
        }
    }
    return best_kind;
}

inline fn parse_q_part(s: const u8[:]) -> i64 {
    var i: i64 = 0;
    while i < s.len && s[i] == 32 { i += 1; }
    if i + 2 > s.len || s[i] != 113 || s[i + 1] != 61 { return -1; }
    let q = s[i + 2..];
    if q.len == 0 { return -1; }
    if q == "1" || q == "1.0" || q == "1.00" { return 1000; }
    if q == "0" || q == "0.0" || q == "0.00" { return 0; }
    if q.len >= 3 && q[0] == 48 && q[1] == 46 {
        let d1 = if q[2] >= 48 && q[2] <= 57 { (q[2] - 48) as i64 } else { return -1; };
        let d2 = if q.len >= 4 && q[3] >= 48 && q[3] <= 57 { (q[3] - 48) as i64 } else { 0 };
        return d1 * 100 + d2 * 10;
    }
    return -1;
}
