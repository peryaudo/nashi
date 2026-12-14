// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.mergeAttributes(_:mergePolicy:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_mergeAttributes_mergePolicy(_ r: Recorder) {
    let signature:
        (inout AttributedString, AttributeContainer, AttributedString.AttributeMergePolicy) -> Void = {
            $0.mergeAttributes($1, mergePolicy: $2)
        }
    _ = signature
    r.record("compiled", true)
}
