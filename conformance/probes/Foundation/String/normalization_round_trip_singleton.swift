// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_normalization_round_trip_singleton(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let original = "\u{212B}"
    let back = original.decomposedStringWithCanonicalMapping.precomposedStringWithCanonicalMapping
    r.record("scalars", sc(back))
}
