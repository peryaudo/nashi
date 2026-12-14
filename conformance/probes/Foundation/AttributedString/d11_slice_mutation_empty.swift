// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d11_slice_mutation_empty(_ r: Recorder) {
    var base = AttributedString("abcd")
    let middle = base.index(base.startIndex, offsetByCharacters: 2)
    base[middle..<middle].languageIdentifier = "en"
    let slice = base[middle..<middle]
    r.record("baseLanguages", base.runs.map { $0.languageIdentifier })
    r.record("sliceLanguage", slice.languageIdentifier)
}
