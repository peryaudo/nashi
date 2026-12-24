// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_TabView_compile_builder_ten_tabs(_ r: Recorder) {
    let reference = { @MainActor in
        _ = TabView {
            Tab("T0", systemImage: "star") { Color.red }
            Tab("T1", systemImage: "star") { Color.red }
            Tab("T2", systemImage: "star") { Color.red }
            Tab("T3", systemImage: "star") { Color.red }
            Tab("T4", systemImage: "star") { Color.red }
            Tab("T5", systemImage: "star") { Color.red }
            Tab("T6", systemImage: "star") { Color.red }
            Tab("T7", systemImage: "star") { Color.red }
            Tab("T8", systemImage: "star") { Color.red }
            Tab("T9", systemImage: "star") { Color.red }
        }
    }
    _ = reference
    r.record("compiles", true)
}
