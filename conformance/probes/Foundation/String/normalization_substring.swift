// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_normalization_substring(_ r: Recorder) {
    func sc(_ s: String) -> [String] {
        s.unicodeScalars.map { String($0.value, radix: 16) }
    }
    let slice = "x\u{E9}\u{FB01}y".dropFirst(1).dropLast(1)
    r.record("decomposedCanonical", sc(slice.decomposedStringWithCanonicalMapping))
    r.record("precomposedCanonical", sc(slice.precomposedStringWithCanonicalMapping))
    r.record("decomposedCompatibility", sc(slice.decomposedStringWithCompatibilityMapping))
    r.record("precomposedCompatibility", sc(slice.precomposedStringWithCompatibilityMapping))
}
