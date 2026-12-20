// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_conformances_NavigationLink(_ r: Recorder) {
    let compile = {
        func require0<T: View>(_ type: T.Type) {}
        require0(NavigationLink<Text, Text>.self)
    }
    _ = compile
    r.record("compiles", true)
}
