// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private func linkedRows() -> some View {
    List {
        NavigationLink(value: 1) { Color.red.frame(height: 60) }
        NavigationLink(value: 2) { Color(UIColor(red: 0, green: 0, blue: 1, alpha: 1)).frame(height: 60) }
    }
    .navigationDestination(for: Int.self) { _ in EmptyView() }
    .navigationTitle("Root")
}

@MainActor
func probe_SwiftUI_SystemFont_first_screen_links_toolbar_before_refresh(_ r: Recorder) {
    let root = NavigationStack {
        linkedRows()
            .searchable(text: .constant(""))
            .toolbar {
                ToolbarItem {
                    Button(action: {}) { Color(UIColor(red: 0, green: 1, blue: 0, alpha: 1)).frame(width: 24, height: 24) }
                }
            }
            .refreshable { }
    }
    .environment(\.locale, Locale(identifier: "en_US"))
    let host = UIHostingController(rootView: root)
    let originalWindows = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originalWindows.count == 1 ? originalWindows.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.12)
    window.layoutIfNeeded()
    r.snapshotCurrent("hierarchy", window)
}
