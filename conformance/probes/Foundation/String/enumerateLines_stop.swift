// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateLines_stop(_ r: Recorder) {
    var lines: [String] = []
    "one\ntwo\nthree\nfour".enumerateLines { line, stop in
        lines.append(line)
        if line == "two" { stop = true }
    }
    r.record("lines", lines)
}
