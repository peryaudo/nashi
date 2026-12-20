// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ContentBuilder_typealias(_ r: Recorder) {
    func reference<Content: View>(@ViewBuilder content: () -> Content) -> Content { content() }
    let compile = { reference { Text("Builder") } }
    _ = compile
    r.record("compiles", true)
}
