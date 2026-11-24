// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_set_combining_mark_separator(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let parts = "ae\u{301}b".components(separatedBy: CharacterSet(charactersIn: "\u{301}"))
    r.record("parts", parts.map { sc($0) })
}
