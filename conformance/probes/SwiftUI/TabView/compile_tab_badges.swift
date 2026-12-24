// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_TabView_compile_tab_badges(_ r: Recorder) {
    let reference = { @MainActor in
        let title = String("A")
        let key: LocalizedStringKey = "A"
        _ = TabView {
            Tab("A", systemImage: "star") { Color.red }.badge(1)
            Tab("B", systemImage: "star") { Color.red }.badge(Text("x"))
            Tab("C", systemImage: "star") { Color.red }.badge(nil as Text?)
            Tab("D", systemImage: "star") { Color.red }.badge(key)
            Tab("E", systemImage: "star") { Color.red }.badge(title)
        }
    }
    _ = reference
    r.record("compiles", true)
}
