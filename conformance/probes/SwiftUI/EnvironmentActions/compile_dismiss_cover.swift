// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private func sendable<Value: Sendable & SendableMetatype>(_: Value.Type) {}

@MainActor
func probe_SwiftUI_EnvironmentActions_compile_dismiss_cover(_ r: Recorder) {
    sendable(DismissAction.self)
    let read = { (values: EnvironmentValues) -> DismissAction in values.dismiss }
    let run = { @MainActor (action: DismissAction) in action() }
    let plain = { (base: Color, shown: Binding<Bool>) in
        base.fullScreenCover(isPresented: shown) { Color.red }
    }
    let explicit = { (base: Color, shown: Binding<Bool>, done: @escaping () -> Void) in
        base.fullScreenCover(isPresented: shown, onDismiss: done, content: {
            Color.red
            Color.clear
        })
    }
    let empty = { (base: Color, shown: Binding<Bool>) in
        base.fullScreenCover(isPresented: shown, onDismiss: nil) { EmptyView() }
    }
    _ = (read, run, plain, explicit, empty)
    r.record("compiles", true)
}
