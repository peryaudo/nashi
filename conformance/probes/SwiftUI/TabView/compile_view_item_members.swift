// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_TabView_compile_view_item_members(_ r: Recorder) {
    let reference = { @MainActor in
        let title: String? = "A"
        let key: LocalizedStringKey? = "A"
        _ = Color.red.badge(1)
        _ = Color.red.badge(Text("x"))
        _ = Color.red.badge(nil as Text?)
        _ = Color.red.badge(key)
        _ = Color.red.badge(title)
        _ = Color.red.tabItem { Text("A") }
        _ = Color.red.tag(1, includeOptional: false)
    }
    _ = reference
    r.record("compiles", true)
}
