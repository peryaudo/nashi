// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u7_slice_equality_altered_variant(_ r: Recorder) {
    var value = AttributedString("abcdef")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    let lhs = value[..<middle]
    r.record(
        "equal",
        lhs
            == AttributedString(
                "abc", attributes: AttributeContainer[dynamicMember: \.languageIdentifier]("it")))
}
