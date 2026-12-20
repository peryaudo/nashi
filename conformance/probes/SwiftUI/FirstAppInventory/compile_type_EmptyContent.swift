// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_EmptyContent(_ r: Recorder) {
    let reference = { () -> EmptyView in ViewBuilder.buildBlock() }
    _ = reference
    r.record("compiles", true)
}
