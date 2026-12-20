// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Environment_wrappedValue(_ r: Recorder) {
    let reference = {
        let value = Environment(\.colorScheme)
        let _: ColorScheme = value.wrappedValue
    }
    _ = reference
    r.record("compiles", true)
}
