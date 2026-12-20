import std;
import web_i18n from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let hdrs = ["zh-CN", "zh-TW", "zh-CN;q=0", "fr-FR;q=0.4, zh-CN;q=0.9", "de-DE", "en;q=2.0"];
    let wants = ["zh-CN", "zh-CN", "en-US", "zh-CN", "en-US", ""];
    for hi in 6 {
        for sup_ok in 2 {
            var out = str("keep");
            let sup = if sup_ok == 1 { "en-US,zh-CN,fr-FR" } else { "" };
            let r = web_i18n::choose_locale(hdrs[hi], sup, "en-US", out);
            let exp = sup_ok == 1 && hi < 5;
            let post = if exp {
                r.rc == 0 && out[..] == wants[hi] && r.used_fallback == (hi == 2 || hi == 4)
            } else {
                r.rc != 0 && out[..] == "keep"
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
