// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateLines_stop_at_first_call(_ r: Recorder) {
    var seen: [String] = []
    "red\r\ngreen\r\nblue".enumerateLines { line, stop in
        seen.append(line)
        stop = true
    }
    r.record("seen", seen)
}
