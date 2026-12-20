// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_DynamicProperty(_ r: Recorder) {
    func require<T: DynamicProperty>(_ type: T.Type) {}
    let _: (any DynamicProperty).Type = (any DynamicProperty).self
    r.record("compiles", true)
}
