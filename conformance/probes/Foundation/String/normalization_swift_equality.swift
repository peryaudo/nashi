// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_normalization_swift_equality(_ r: Recorder) {
    let original = "\u{E9}\u{D55C}"
    r.record("decomposedEqual", original.decomposedStringWithCanonicalMapping == original)
    r.record("decomposedSameScalars", Array(original.decomposedStringWithCanonicalMapping.unicodeScalars) == Array(original.unicodeScalars))
    r.record("compatibilityEqual", "\u{FB01}".decomposedStringWithCompatibilityMapping == "\u{FB01}")
}
