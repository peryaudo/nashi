// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.settingAttributes(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_settingAttributes(_ r: Recorder) {
    func check<T: AttributedStringProtocol>(_ x: T, _ a: AttributeContainer) -> AttributedString {
        x.settingAttributes(a)
    }
    r.record("compiled", true)
}
