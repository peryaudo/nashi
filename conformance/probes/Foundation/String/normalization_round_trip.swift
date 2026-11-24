// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_normalization_round_trip(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let composed = "\u{1EC7}\u{D55C}\u{E9}"
    let back = composed.decomposedStringWithCanonicalMapping.precomposedStringWithCanonicalMapping
    r.record("scalars", sc(back))
    r.record("sameScalars", Array(back.unicodeScalars) == Array(composed.unicodeScalars))
}
