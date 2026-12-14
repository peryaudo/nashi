// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d23_container_merge_current_variant(_ r: Recorder) {
    var value = AttributeContainer.languageIdentifier("en")
    let other = AttributeContainer.languageIdentifier("it").replacementIndex(1)
    let policy: AttributedString.AttributeMergePolicy = .keepCurrent
    value.merge(other, mergePolicy: policy)
    let result = value
    r.record("language", result.languageIdentifier)
    r.record("index", result.replacementIndex)
    r.record("receiver", value.languageIdentifier)
}
