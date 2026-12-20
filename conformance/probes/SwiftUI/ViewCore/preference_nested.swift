// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Key: PreferenceKey {
    static let defaultValue: [Int] = []
    static func reduce(value: inout [Int], nextValue: () -> [Int]) {
        value += nextValue()
    }
}

@MainActor
func probe_SwiftUI_ViewCore_preference_nested(_ r: Recorder) {
    var events: [[Int]] = []
    let root = Color.clear.preference(key: Key.self, value: [7]).preference(key: Key.self, value: [8])
    let host = UIHostingController(rootView: root.onPreferenceChange(Key.self) { events.append($0) })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = host
    window.makeKeyAndVisible()
    r.record("afterAttach", events)
    window.layoutIfNeeded()
    r.record("afterLayout", events)
    ProbeRunLoop.run(for: 0.05)
    r.record("afterTurn", events)
    r.snapshotCurrent("tree", host.view)
    ProbeRunLoop.run(for: 0.03)
    r.record("late", events)
}
