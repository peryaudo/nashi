// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateLines_mixed_terminators(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    var lines: [String] = []
    "a\r\nb\nc\rd\u{2028}e".enumerateLines { line, _ in lines.append(line) }
    r.record("count", lines.count)
    r.record("lines", lines.map { sc($0) })
}
