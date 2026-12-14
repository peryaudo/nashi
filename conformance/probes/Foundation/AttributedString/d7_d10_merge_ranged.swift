// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d7_d10_merge_ranged(_ r: Recorder) {
    let old = AttributeContainer.languageIdentifier("en")
    let new = AttributeContainer.languageIdentifier("fr").replacementIndex(2)
    var value = AttributedString("abc", attributes: old)
    value.alternateDescription = "caption"
    let original = value
    let middle = value.index(afterCharacter: value.startIndex)
    value[middle...].mergeAttributes(new, mergePolicy: .keepCurrent)
    r.record("languages", value.runs.map { $0.languageIdentifier })
    r.record("indices", value.runs.map { $0.replacementIndex })
    r.record("captions", value.runs.map { $0.alternateDescription })
    r.record("original", original.languageIdentifier)
}
