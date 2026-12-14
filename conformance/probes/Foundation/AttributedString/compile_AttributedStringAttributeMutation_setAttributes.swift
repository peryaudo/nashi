// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringAttributeMutation.setAttributes(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringAttributeMutation_setAttributes(_ r: Recorder)
{
    func check<T: AttributedStringAttributeMutation>(_ x: inout T, _ a: AttributeContainer) {
        x.setAttributes(a)
    }
    r.record("compiled", true)
}
