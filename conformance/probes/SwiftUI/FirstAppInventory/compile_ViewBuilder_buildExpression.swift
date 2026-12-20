// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ViewBuilder_buildExpression(_ r: Recorder) {
    func reference<T: View>(_ value: T) -> T { ViewBuilder.buildExpression(value) }
    let typed = { () -> Text in reference(Text("Expression")) }
    _ = typed
    r.record("compiles", true)
}
