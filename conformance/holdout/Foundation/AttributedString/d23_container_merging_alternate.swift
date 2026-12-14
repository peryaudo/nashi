// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d23_container_merging_alternate(_ r: Recorder) {
    var value = AttributeContainer.languageIdentifier("it")
    let other = AttributeContainer.languageIdentifier("fr").replacementIndex(1)
    let policy: AttributedString.AttributeMergePolicy = .keepCurrent
    let result = value.merging(other, mergePolicy: policy)
    r.record("language", result.languageIdentifier)
    r.record("index", result.replacementIndex)
    r.record("receiver", value.languageIdentifier)
}
