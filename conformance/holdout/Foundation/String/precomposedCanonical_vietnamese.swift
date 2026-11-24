// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_precomposedCanonical_vietnamese(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sc("e\u{323}\u{302}".precomposedStringWithCanonicalMapping))
    r.record("otherOrder", sc("e\u{302}\u{323}".precomposedStringWithCanonicalMapping))
}
