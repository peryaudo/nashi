// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateLines_next_line_runs(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    var lines: [String] = []
    "\u{85}a\u{2029}\u{2029}b\r\n\r\n\u{0B}c\u{0C}d\n".enumerateLines { line, _ in lines.append(line) }
    r.record("count", lines.count)
    r.record("lines", lines.map { sc($0) })
}
