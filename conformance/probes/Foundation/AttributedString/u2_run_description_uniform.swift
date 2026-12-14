// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u2_run_description_uniform(_ r: Recorder) {
    var value = AttributedString("abcdef")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    value.languageIdentifier = "en"
    r.record("description", String(describing: value.runs[value.runs.startIndex]))
}
