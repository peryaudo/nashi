// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringAttributeMutation.mergeAttributes(_:mergePolicy:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringAttributeMutation_mergeAttributes_mergePolicy(
    _ r: Recorder
) {
    func check<T: AttributedStringAttributeMutation>(
        _ x: inout T, _ a: AttributeContainer, _ policy: AttributedString.AttributeMergePolicy
    ) {
        x.mergeAttributes(a, mergePolicy: policy)
    }
    r.record("compiled", true)
}
