// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_string_canonical_reverse(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let parts = "cafe\u{301}|x".components(separatedBy: "\u{E9}")
    r.record("count", parts.count)
    r.record("parts", parts.map { sc($0) })
}
