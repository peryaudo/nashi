// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateLines_stop_after_mixed_terminators(_ r: Recorder) {
    var seen: [String] = []
    "k1\r\nk2\rk3\nk4".enumerateLines { line, stop in
        seen.append(line)
        if line == "k2" { stop = true }
    }
    r.record("seen", seen)
    var first = 0
    "".enumerateLines { _, stop in
        first += 1
        stop = true
    }
    r.record("emptyCalls", first)
}
