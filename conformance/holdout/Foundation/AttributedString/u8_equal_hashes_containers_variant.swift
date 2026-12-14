// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u8_equal_hashes_containers_variant(_ r: Recorder) {
    var value = AttributedString("abcdef")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    let lhs = AttributeContainer.replacementIndex(3).languageIdentifier("en")
    let rhs = AttributeContainer.languageIdentifier("en").replacementIndex(3)
    r.record("equal", lhs == rhs)
    r.record("equalHash", lhs.hashValue == rhs.hashValue)
}
