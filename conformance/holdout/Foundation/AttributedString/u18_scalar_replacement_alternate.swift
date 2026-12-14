// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u18_scalar_replacement_alternate(_ r: Recorder) {
    var value = AttributedString(
        "e\u{301}x", attributes: AttributeContainer[dynamicMember: \.languageIdentifier]("en"))
    let combining = value.index(afterUnicodeScalar: value.startIndex)
    let next = value.index(afterUnicodeScalar: combining)
    value.unicodeScalars.replaceSubrange(combining..<next, with: "\u{300}".unicodeScalars)
    r.record("scalars", value.unicodeScalars.map { $0.value })
    r.record("characters", value.characters.count)
    r.record("languages", value.runs.map { $0.languageIdentifier })
}
