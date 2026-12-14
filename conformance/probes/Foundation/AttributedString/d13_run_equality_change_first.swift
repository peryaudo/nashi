// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d13_run_equality_change_first(_ r: Recorder) {
    var value = AttributedString("abcdef")
    let middle = value.index(value.startIndex, offsetByCharacters: 3)
    value[..<middle].languageIdentifier = "en"
    value[middle...].languageIdentifier = "fr"

    let original = value
    value[..<middle].languageIdentifier = "ja"
    r.record("runsEqual", original.runs == value.runs)
    r.record("firstEqual", original.runs[original.runs.startIndex] == value.runs[value.runs.startIndex])
}
