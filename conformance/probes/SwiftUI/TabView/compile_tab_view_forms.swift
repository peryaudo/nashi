// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_TabView_compile_tab_view_forms(_ r: Recorder) {
    let reference = { @MainActor in
        let selection = Binding.constant(1)
        let optional = Binding<Int?>.constant(nil)
        let _: TabView<Never, Color> = TabView { Color.red }
        _ = TabView { Tab("A", systemImage: "star") { Color.red } }
        let _: TabView<Int, Color> = TabView(selection: selection) { Color.red }
        _ = TabView(selection: optional) { Color.red }
        _ = TabView(selection: selection) { Tab("A", systemImage: "star", value: 1) { Color.red } }
    }
    _ = reference
    r.record("compiles", true)
}
