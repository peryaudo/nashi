// SPDX-License-Identifier: Apache-2.0
// A2: description of an unstarted Thread() without a name and with name "probe.thread", with
// addresses masked and then every run of decimal digits replaced by <n> (a number the process
// assigns is never recorded).
// Every 0x and the hexadecimal digits after it are replaced by 0x<addr>.
import Foundation
import ProbeKit

private func mask(_ s: String) -> String {
    let chars = Array(s)
    var out = ""
    var i = 0
    while i < chars.count {
        if chars[i] == "0", i + 1 < chars.count, chars[i + 1] == "x" {
            out += "0x<addr>"
            i += 2
            while i < chars.count, chars[i].isHexDigit { i += 1 }
        } else {
            out.append(chars[i])
            i += 1
        }
    }
    return out
}


private func maskDigits(_ s: String) -> String {
    var out = ""
    var inRun = false
    for c in s {
        if c.isASCII, c.isNumber {
            if !inRun { out += "<n>" }
            inRun = true
        } else {
            out.append(c)
            inRun = false
        }
    }
    return out
}

func probe_Foundation_Threading_a2_description_thread(_ r: Recorder) {
    let unnamed = Thread()
    let named = Thread()
    named.name = "probe.thread"
    r.record("unnamed", maskDigits(mask(unnamed.description)))
    r.record("named", maskDigits(mask(named.description)))
}
