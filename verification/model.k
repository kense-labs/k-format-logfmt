import std;
import format_logfmt from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for key_ok in 2 {
        for quoted in 2 {
            for close_q in 2 {
                for extra_bare in 2 {
                    var s = str(if key_ok == 1 { "msg=" } else { "=msg " });
                    if quoted == 1 {
                        s.append("\"hi all");
                        if close_q == 1 { s.append("\""); }
                    } else {
                        s.append("hi");
                    }
                    if extra_bare == 1 {
                        s.append(" flag");
                    }
                    let expected = key_ok == 1 && (quoted == 0 || close_q == 1);
                    var rec = format_logfmt::LogRecord { .. };
                    let rc = format_logfmt::parse_log(s[..], rec);
                    let actual = rc == 0;
                    let post = if expected {
                        rec.count == 1 + extra_bare && rec.fields[0].key[..] == "msg"
                    } else {
                        rec.count == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }

    var rec2 = format_logfmt::LogRecord { .. };
    let rcp = format_logfmt::parse_log("level=info msg=\"hi all\" ok", rec2);
    var fv: u8[..63] = "";
    let ok_g = format_logfmt::get_field(rec2, "msg", fv);
    var fmt_out: u8[..255] = "";
    let rcf = format_logfmt::format_log(rec2, fmt_out);
    var fv2: u8[..63] = "";
    let ok_f = format_logfmt::find_value(fmt_out[..], "level", fv2);
    law(idx, true, rcp == 0 && rcf == 0 && ok_g && ok_f, fv[..] == "hi all" && fv2[..] == "info");
}
