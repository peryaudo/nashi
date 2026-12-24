// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_TabView_compile_optional_value_tabs(_ r: Recorder) {
    let reference = { @MainActor in
        let title = String("A")
        let key: LocalizedStringKey = "A"
        _ = TabView(selection: Binding<Int?>.constant(nil)) {
            Tab(value: 1) { Color.red }
            Tab(value: 2) { Color.red } label: { Text("A") }
            Tab(key, systemImage: "star", value: 3) { Color.red }
            Tab(title, systemImage: "star", value: 4) { Color.red }
            Tab(key, image: "none", value: 5) { Color.red }
            Tab(title, image: "none", value: 6) { Color.red }
        }
    }
    _ = reference
    r.record("compiles", true)
}
