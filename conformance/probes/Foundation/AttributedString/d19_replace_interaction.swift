// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d19_replace_interaction(_ r: Recorder) {
    var value = AttributedString(
        "abc", attributes: AttributeContainer[dynamicMember: \.languageIdentifier]("fr"))
    let inserted = AttributedString(
        "XY", attributes: AttributeContainer[dynamicMember: \.replacementIndex](2))
    let middle = value.index(afterCharacter: value.startIndex)
    value.replaceSubrange(...middle, with: inserted[inserted.startIndex...])
    r.record("text", String(value.characters))
    r.record("languages", value.runs.map { $0.languageIdentifier })
    r.record("indices", value.runs.map { $0.replacementIndex })
}
