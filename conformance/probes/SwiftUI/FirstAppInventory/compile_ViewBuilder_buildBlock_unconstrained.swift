// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ViewBuilder_buildBlock_unconstrained(_ r: Recorder) {
    func reference<T: View>(_ value: T) -> T { ViewBuilder.buildBlock(value) }
    let typed = { () -> Text in reference(Text("Content")) }
    _ = typed
    r.record("compiles", true)
}
