// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Sheet_compile_sheet(_ r: Recorder) {
    let defaultDismiss = { (base: Color, condition: Binding<Bool>) in
        base.sheet(isPresented: condition) { Color.red }
    }
    let explicitNil = { (base: Color, condition: Binding<Bool>) in
        base.sheet(isPresented: condition, onDismiss: nil) {
            Color.red
            Color.clear
        }
    }
    let callback = { (base: Color, condition: Binding<Bool>, dismiss: @escaping () -> Void) in
        base.sheet(isPresented: condition, onDismiss: dismiss, content: { EmptyView() })
    }
    _ = (defaultDismiss, explicitNil, callback)
    r.record("compiles", true)
}
