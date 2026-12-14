// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.merging(_:mergePolicy:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_merging_mergePolicy(_ r: Recorder) {
    let signature:
        (AttributeContainer, AttributeContainer, AttributedString.AttributeMergePolicy) -> AttributeContainer =
            { $0.merging($1, mergePolicy: $2) }
    _ = signature
    r.record("compiled", true)
}
