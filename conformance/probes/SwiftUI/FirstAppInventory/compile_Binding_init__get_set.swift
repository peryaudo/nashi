// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Binding_init__get_set(_ r: Recorder) {
    let reference = {
        let get: @Sendable () -> Int = { 3 }
        let set: @Sendable (Int) -> Void = { _ in }
        let _: Binding<Int> = Binding(get: get, set: set)
    }
    _ = reference
    r.record("compiles", true)
}
