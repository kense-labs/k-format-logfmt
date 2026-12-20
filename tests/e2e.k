import std;
import format_logfmt from "..";

fn main() {
    var rec = format_logfmt::LogRecord { .. };
    assert(format_logfmt::parse_log("level=info msg=\"hello world\" ok", rec) == 0 && rec.count == 3);
    assert(rec.fields[0].val[..] == "info" && rec.fields[1].val[..] == "hello world" && rec.fields[2].val[..] == "true");

    let rc_q = format_logfmt::parse_log("msg=\"unclosed", rec);
    assert(rc_q == 2 && format_logfmt::logfmt_diagnostic(rc_q) == "unterminated_quote");
    assert(rec.count == 3);
    print("E2E OK");
}
