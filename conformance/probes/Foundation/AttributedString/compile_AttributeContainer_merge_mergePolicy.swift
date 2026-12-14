// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.merge(_:mergePolicy:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_merge_mergePolicy(_ r: Recorder) {
    let signature:
        (inout AttributeContainer, AttributeContainer, AttributedString.AttributeMergePolicy) -> Void = {
            $0.merge($1, mergePolicy: $2)
        }
    _ = signature
    r.record("compiled", true)
}
