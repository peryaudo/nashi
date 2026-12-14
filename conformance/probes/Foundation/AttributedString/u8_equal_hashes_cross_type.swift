// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u8_equal_hashes_cross_type(_ r: Recorder) {
    var value = AttributedString("abcdef")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    let lhs = value[..<middle]
    let rhs = AttributedString(lhs)
    r.record("equal", lhs == rhs)
    r.record("equalHash", lhs.hashValue == rhs.hashValue)
}
