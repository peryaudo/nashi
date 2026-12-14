// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u12_merge_match_absent_variant(_ r: Recorder) {
    var value = AttributedString(
        "abc", attributes: AttributeContainer[dynamicMember: \.languageIdentifier]("en"))
    value.mergeAttributes(AttributeContainer[dynamicMember: \.replacementIndex](9), mergePolicy: .keepCurrent)
    r.record("languages", value.runs.map { $0.languageIdentifier })
    r.record("indices", value.runs.map { $0.replacementIndex })
}
