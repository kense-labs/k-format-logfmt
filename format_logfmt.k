namespace format_logfmt;

import std;
import .internal.format_logfmt_core;

struct LogField {
    key: u8[..31] = "",
    val: u8[..63] = "",
}

struct LogRecord {
    fields:    LogField[16] = [LogField { .. }; 16],
    count:     i64          = 0,
    error_col: i64          = 0,
}

inline fn logfmt_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_key"; }
    if rc == 2 { return "unterminated_quote"; }
    return "capacity_exceeded";
}

fn parse_log(line: const u8[:], out: LogRecord&) -> i64 {
    var next = LogRecord { .. };
    var p: i64 = 0;
    while p < line.len {
        while p < line.len && (line[p] == 32 || line[p] == 9) {
            p += 1;
        }
        if p >= line.len {
            break;
        }
        let ks = p;
        while p < line.len && format_logfmt_core::is_key_char(line[p]) {
            p += 1;
        }
        let ke = p;
        if ke == ks || ke - ks > 31 {
            out.error_col = ks + 1;
            return 1;
        }
        var val: u8[..63] = "true";
        if p < line.len && line[p] == 61 {
            p += 1;
            if p < line.len && line[p] == 34 {
                p += 1;
                let vs = p;
                while p < line.len && line[p] != 34 {
                    if line[p] == 92 && p + 1 < line.len { p += 2; } else { p += 1; }
                }
                let unclosed_q = p >= line.len;
                if unclosed_q {
                    out.error_col = vs;
                    return 2;
                }
                let ve = p;
                if p < line.len {
                    p += 1;
                }
                if ve - vs > 63 { return 3; }
                val = format_logfmt_core::_k_sub(line[..], vs, ve);
            } else {
                let vs = p;
                while p < line.len && line[p] != 32 && line[p] != 9 {
                    p += 1;
                }
                if p - vs > 63 { return 3; }
                val = line[vs..p];
            }
        } else if p < line.len && line[p] != 32 && line[p] != 9 {
            out.error_col = p + 1;
            return 1;
        }
        if next.count >= 16 {
            return 3;
        }
        next.fields[(next.count) & 15] = LogField { key: format_logfmt_core::_k_sub(line[..], ks, ke), val: val[..] };
        next.count += 1;
    }
    out = next;
    return 0;
}
