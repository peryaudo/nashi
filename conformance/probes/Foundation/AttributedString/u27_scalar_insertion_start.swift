// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u27_scalar_insertion_start(_ r: Recorder) {
    var value = AttributedString("abcd")
    let boundary = value.index(value.startIndex, offsetByUnicodeScalars: 2)
    value[..<boundary].languageIdentifier = "en"
    value[boundary...].languageIdentifier = "fr"

    let position = value.startIndex
    value.unicodeScalars.insert("X", at: position)
    r.record("texts", value.runs.map { String(value[$0.range].characters) })
    r.record("languages", value.runs.map { $0.languageIdentifier })
}
