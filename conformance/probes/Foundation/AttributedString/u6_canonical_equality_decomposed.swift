// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u6_canonical_equality_decomposed(_ r: Recorder) {
    let lhs = AttributedString("é")
    let rhs = AttributedString("e\u{301}")
    r.record("equal", lhs == rhs)
    r.record("characters", [lhs.characters.count, rhs.characters.count])
    r.record("scalars", [lhs.unicodeScalars.count, rhs.unicodeScalars.count])
}
