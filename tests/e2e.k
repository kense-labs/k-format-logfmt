import std;
import format_logfmt from "..";

fn main() {
    var rec = format_logfmt::LogRecord { .. };
    assert(format_logfmt::parse_log("level=info msg=\"hello world\" ok", rec) == 0 && rec.count == 3);
    assert(rec.fields[0].val[..] == "info" && rec.fields[1].val[..] == "hello world" && rec.fields[2].val[..] == "true");

    let rc_q = format_logfmt::parse_log("msg=\"unclosed", rec);
    assert(rc_q == 2 && format_logfmt::logfmt_diagnostic(rc_q) == "unterminated_quote");
    assert(rec.count == 3);

    // Trailing whitespace, invalid key, bad delimiter, capacity exceeded & diagnostic
    assert(format_logfmt::parse_log("a=1  ", rec) == 0 && rec.count == 1);
    assert(format_logfmt::parse_log("!bad", rec) == 1);
    assert(format_logfmt::parse_log("a!b", rec) == 1);
    assert(format_logfmt::parse_log("k0 k1 k2 k3 k4 k5 k6 k7 k8 k9 k10 k11 k12 k13 k14 k15 k16", rec) == 3);
    assert(format_logfmt::logfmt_diagnostic(3) == "capacity_exceeded");

    // get_field, format_log, find_value
    assert(format_logfmt::parse_log("level=info msg=\"hello world\" ok", rec) == 0);
    var fv: u8[..63] = "";
    assert(format_logfmt::get_field(rec, "msg", fv) && fv[..] == "hello world");
    assert(!format_logfmt::get_field(rec, "nope", fv));
    var out_line: u8[..255] = "";
    assert(format_logfmt::format_log(rec, out_line) == 0);
    assert(out_line[..] == "level=info msg=\"hello world\" ok=true");
    assert(format_logfmt::find_value("level=warn msg=\"hi there\" ok", "msg", fv) && fv[..] == "hi there");
    assert(format_logfmt::find_value("level=warn ok", "ok", fv) && fv[..] == "true");

    print("E2E OK");
}
