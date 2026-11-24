// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCanonical_mark_order(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sc("a\u{323}\u{301}".precomposedStringWithCanonicalMapping))
    r.record("reordered", sc("a\u{301}\u{323}".precomposedStringWithCanonicalMapping))
}
