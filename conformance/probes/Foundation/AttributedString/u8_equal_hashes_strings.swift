// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u8_equal_hashes_strings(_ r: Recorder) {
    var value = AttributedString("abcdef")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    let lhs = value
    let rhs = AttributedString(value[value.startIndex...])
    r.record("equal", lhs == rhs)
    r.record("equalHash", lhs.hashValue == rhs.hashValue)
}
