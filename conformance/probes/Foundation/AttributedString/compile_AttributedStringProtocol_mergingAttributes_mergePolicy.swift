// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.mergingAttributes(_:mergePolicy:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_mergingAttributes_mergePolicy(
    _ r: Recorder
) {
    func check<T: AttributedStringProtocol>(
        _ x: T, _ a: AttributeContainer, _ p: AttributedString.AttributeMergePolicy
    ) -> AttributedString {
        x.mergingAttributes(a, mergePolicy: p)
    }
    r.record("compiled", true)
}
