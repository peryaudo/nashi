// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_enumerateLines_nel_and_crlf_runs(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    var lines: [String] = []
    "x\u{85}\u{85}y\r\n\r\nz".enumerateLines { line, _ in lines.append(line) }
    r.record("count", lines.count)
    r.record("lines", lines.map { sc($0) })
}
