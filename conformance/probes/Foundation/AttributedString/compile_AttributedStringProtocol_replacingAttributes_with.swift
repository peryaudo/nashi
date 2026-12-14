// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.replacingAttributes(_:with:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_replacingAttributes_with(
    _ r: Recorder
) {
    func check<T: AttributedStringProtocol>(_ x: T, _ a: AttributeContainer, _ b: AttributeContainer)
        -> AttributedString
    {
        x.replacingAttributes(a, with: b)
    }
    r.record("compiled", true)
}
