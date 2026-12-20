// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Key: PreferenceKey {
    static let defaultValue: Int? = nil
    static func reduce(value: inout Int?, nextValue: () -> Int?) {
        if let next = nextValue() { value = next }
    }
}

@MainActor
private final class Journal {
    var events: [Int?] = []
    var count = 0
    var change: ((Int?) -> Void)?
}

private struct Root: View {
    let journal: Journal
    @State private var value: Int? = nil
    var body: some View {
        journal.count += 1
        journal.change = { value = $0 }
        return Color.clear.preference(key: Key.self, value: value)
    }
}

@MainActor
func probe_SwiftUI_ViewCore_preference_optional_initial_nil(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Root(journal: journal).onPreferenceChange(Key.self) {
        journal.events.append($0)
    })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = host
    window.makeKeyAndVisible()
    for step in 0..<3 {
        if step == 1 { journal.change?(8) }
        if step == 2 { journal.change?(nil) }
        window.layoutIfNeeded()
        r.record("afterLayout" + String(step), journal.events)
        ProbeRunLoop.run(for: 0.05)
        r.record("afterTurn" + String(step), journal.events)
        r.record("counts" + String(step), journal.count)
        r.snapshotCurrent("tree" + String(step), host.view)
    }
}
