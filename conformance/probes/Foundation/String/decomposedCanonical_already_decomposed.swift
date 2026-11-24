// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_decomposedCanonical_already_decomposed(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    r.record("value", sc("e\u{301}".decomposedStringWithCanonicalMapping))
    r.record("ascii", sc("plain".decomposedStringWithCanonicalMapping))
}
