// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringAttributeMutation.replaceAttributes(_:with:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringAttributeMutation_replaceAttributes_with(
    _ r: Recorder
) {
    func check<T: AttributedStringAttributeMutation>(
        _ x: inout T, _ a: AttributeContainer, _ b: AttributeContainer
    ) {
        x.replaceAttributes(a, with: b)
    }
    r.record("compiled", true)
}
