// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_string_canonical(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let parts = "caf\u{E9}-x".components(separatedBy: "e\u{301}")
    r.record("count", parts.count)
    r.record("parts", parts.map { sc($0) })
}
