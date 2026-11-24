// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateLines_vertical_tab_form_feed(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    var lines: [String] = []
    "a\u{B}b\u{C}c".enumerateLines { line, _ in lines.append(line) }
    r.record("count", lines.count)
    r.record("lines", lines.map { sc($0) })
}
