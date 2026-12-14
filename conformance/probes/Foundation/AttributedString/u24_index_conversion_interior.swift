// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u24_index_conversion_interior(_ r: Recorder) {
    let text = "ae\u{301}b"
    let value = AttributedString(text)
    let scalar = text.unicodeScalars.index(text.unicodeScalars.startIndex, offsetBy: 2)
    let attributed = AttributedString.Index(scalar, within: value)
    r.record("hasAttributedIndex", attributed != nil)
    r.record("roundTrip", attributed.map { String.Index($0, within: text) == scalar })
    let scalarOffset = text.unicodeScalars.distance(from: text.startIndex, to: scalar)
    let independentlyLocated = value.index(value.startIndex, offsetByUnicodeScalars: scalarOffset)
    let stringIndex = String.Index(independentlyLocated, within: text)
    r.record("hasStringIndex", stringIndex != nil)
    r.record("sameScalarPosition", stringIndex.map { $0 == scalar })
}
