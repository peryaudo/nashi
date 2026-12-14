// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d11_slice_mutation_detached_variant(_ r: Recorder) {
    var base = AttributedString("abcd")
    let middle = base.index(base.startIndex, offsetByCharacters: 2)
    var slice = base[middle...]
    slice.languageIdentifier = "it"
    r.record("baseLanguages", base.runs.map { $0.languageIdentifier })
    r.record("sliceLanguage", slice.languageIdentifier)
}
