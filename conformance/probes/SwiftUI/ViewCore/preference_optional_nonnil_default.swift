// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Key: PreferenceKey {
    static let defaultValue: Int? = 13
    static func reduce(value: inout Int?, nextValue: () -> Int?) {
        let next = nextValue()
        if next != defaultValue { value = next }
    }
}

@MainActor
private final class Journal {
    var events: [Int?] = []
    var count = 0
    var change: ((Int) -> Void)?
}

private struct Root: View {
    let journal: Journal
    @State private var phase = 0
    var body: some View {
        journal.count += 1
        journal.change = { phase = $0 }
        return Group {
            if phase == 0 {
                Color.clear
            } else if phase == 1 {
                Color.clear.preference(key: Key.self, value: nil)
            } else {
                Color.clear.preference(key: Key.self, value: 7)
            }
        }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_preference_optional_nonnil_default(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Root(journal: journal).onPreferenceChange(Key.self) {
        journal.events.append($0)
    })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = host
    window.makeKeyAndVisible()
    for (index, phase) in [0, 1, 2, 0].enumerated() {
        if index > 0 { journal.change?(phase) }
        window.layoutIfNeeded()
        r.record("layoutEvents" + String(index), journal.events)
        ProbeRunLoop.run(for: 0.045)
        r.record("events" + String(index), journal.events)
        r.record("bodyCount" + String(index), journal.count)
        r.snapshotCurrent("tree" + String(index), host.view)
    }
}
