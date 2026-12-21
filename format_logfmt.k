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

inline fn parse_log(line: const u8[:], out: LogRecord&) -> i64 {
    var kss: i64[16] = [0; 16];
    var kes: i64[16] = [0; 16];
    var vss: i64[16] = [0; 16];
    var ves: i64[16] = [0; 16];
    var cnt: i64 = 0;
    var p: i64 = 0;
    let n = line.len;
    while p < n {
        while p < n && (line[p] == 32 || line[p] == 9) {
            p += 1;
        }
        if p >= n {
            break;
        }
        let ks = p;
        while p < n && format_logfmt_core::is_key_char(line[p]) {
            p += 1;
        }
        let ke = p;
        if ke == ks || ke - ks > 31 {
            out.error_col = ks + 1;
            return 1;
        }
        var vs: i64 = -1;
        var ve: i64 = -1;
        if p < n && line[p] == 61 {
            p += 1;
            if p < n && line[p] == 34 {
                p += 1;
                vs = p;
                while p < n && line[p] != 34 {
                    if line[p] == 92 && p + 1 < n { p += 2; } else { p += 1; }
                }
                if p >= n {
                    out.error_col = vs;
                    return 2;
                }
                ve = p;
                p += 1;
                if ve - vs > 63 { return 3; }
            } else {
                vs = p;
                while p < n && line[p] != 32 && line[p] != 9 {
                    p += 1;
                }
                ve = p;
                if ve - vs > 63 { return 3; }
            }
        } else if p < n && line[p] != 32 && line[p] != 9 {
            out.error_col = p + 1;
            return 1;
        }
        if cnt >= 16 {
            return 3;
        }
        kss[cnt] = ks;
        kes[cnt] = ke;
        vss[cnt] = vs;
        ves[cnt] = ve;
        cnt += 1;
    }
    var i: i64 = 0;
    while i < cnt {
        out.fields[i].key = line[kss[i]..kes[i]];
        if vss[i] < 0 {
            out.fields[i].val = "true";
        } else {
            out.fields[i].val = line[vss[i]..ves[i]];
        }
        i += 1;
    }
    out.count = cnt;
    out.error_col = 0;
    return 0;
}

inline fn get_field(rec: LogRecord, key: const u8[:], out: u8[..63]&) -> bool {
    var i: i64 = 0;
    while i < rec.count && i < 16 {
        if rec.fields[i].key[..] == key {
            out = rec.fields[i].val[..];
            return true;
        }
        i += 1;
    }
    out = "";
    return false;
}

inline fn format_log(rec: LogRecord, out: u8[..255]&) -> i64 {
    out = "";
    var i: i64 = 0;
    while i < rec.count && i < 16 {
        if i > 0 {
            if out.len + 1 > 255 { out = ""; return 3; }
            out.push(32);
        }
        let k = rec.fields[i].key[..];
        let v = rec.fields[i].val[..];
        var need_q = v.len == 0;
        var j: i64 = 0;
        while !need_q && j < v.len {
            let b = v[j];
            if b == 32 || b == 9 || b == 61 || b == 34 {
                need_q = true;
            }
            j += 1;
        }
        let add = k.len + 1 + v.len + (if need_q { 2 } else { 0 });
        if out.len + add > 255 {
            out = "";
            return 3;
        }
        out.append(k);
        out.push(61);
        if need_q {
            out.push(34);
            out.append(v);
            out.push(34);
        } else {
            out.append(v);
        }
        i += 1;
    }
    return 0;
}

inline fn find_value(line: const u8[:], key: const u8[:], out: u8[..63]&) -> bool {
    out = "";
    if key.len == 0 {
        return false;
    }
    var p: i64 = 0;
    let n = line.len;
    while p < n {
        while p < n && (line[p] == 32 || line[p] == 9) {
            p += 1;
        }
        if p >= n {
            break;
        }
        let ks = p;
        while p < n && format_logfmt_core::is_key_char(line[p]) {
            p += 1;
        }
        let ke = p;
        if ke == ks {
            return false;
        }
        var vs: i64 = -1;
        var ve: i64 = -1;
        if p < n && line[p] == 61 {
            p += 1;
            if p < n && line[p] == 34 {
                p += 1;
                vs = p;
                while p < n && line[p] != 34 {
                    if line[p] == 92 && p + 1 < n { p += 2; } else { p += 1; }
                }
                if p >= n { return false; }
                ve = p;
                p += 1;
            } else {
                vs = p;
                while p < n && line[p] != 32 && line[p] != 9 {
                    p += 1;
                }
                ve = p;
            }
        } else if p < n && line[p] != 32 && line[p] != 9 {
            return false;
        }
        if ke - ks == key.len && line[ks..ke] == key {
            if vs < 0 {
                out = "true";
                return true;
            }
            if ve - vs <= 63 {
                out = line[vs..ve];
                return true;
            }
            return false;
        }
    }
    return false;
}
