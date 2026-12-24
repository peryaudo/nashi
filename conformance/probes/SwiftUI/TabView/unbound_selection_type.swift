// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private func selectionName<S, C>(_ view: TabView<S, C>) -> String { String(describing: S.self) }

@MainActor
func probe_SwiftUI_TabView_unbound_selection_type(_ r: Recorder) {
    let tabs = TabView {
        Tab("One", systemImage: "star") { Color.red }
    }
    let views = TabView {
        Color.red.tabItem { Text("One") }
    }
    r.record("tabContent", selectionName(tabs))
    r.record("views", selectionName(views))
}
