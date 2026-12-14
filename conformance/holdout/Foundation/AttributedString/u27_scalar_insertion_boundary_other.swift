// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u27_scalar_insertion_boundary_other(_ r: Recorder) {
    var value = AttributedString("λμνξοπ")
    let boundary = value.index(value.startIndex, offsetByUnicodeScalars: 3)
    value[..<boundary].languageIdentifier = "en"
    value[boundary...].languageIdentifier = "fr"

    let position = boundary
    value.unicodeScalars.insert("漢", at: position)
    r.record("texts", value.runs.map { String(value[$0.range].characters) })
    r.record("languages", value.runs.map { $0.languageIdentifier })
}
