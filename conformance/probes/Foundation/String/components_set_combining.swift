// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_set_combining(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let parts = "xe\u{301}y".components(separatedBy: CharacterSet(charactersIn: "e"))
    r.record("parts", parts.map { sc($0) })
}
