// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Key: PreferenceKey {
    static let defaultValue = 0
    static func reduce(value: inout Int, nextValue: () -> Int) {
        value += nextValue()
    }
}

@MainActor
private final class Journal {
    var inner: [Int] = []
    var outer: [Int] = []
    var bodyValues: [Int] = []
    var didWrite = false
    var layout: (() -> Void)?
}

private struct Root: View {
    let journal: Journal
    @State private var value = 1
    var body: some View {
        journal.bodyValues.append(value)
        return Group {
            Color.clear.preference(key: Key.self, value: value)
                .onPreferenceChange(Key.self) { next in
                    journal.inner.append(next)
                    if next == 1 && !journal.didWrite {
                        journal.didWrite = true
                        value = 7
                        journal.layout?()
                    }
                }
        }.onPreferenceChange(Key.self) { journal.outer.append($0) }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_preference_action_state_write_layout(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Root(journal: journal))
    journal.layout = { [weak host] in host?.view.layoutIfNeeded() }
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil; journal.layout = nil }
    window.rootViewController = host
    window.makeKeyAndVisible()
    func capture(_ phase: String) {
        r.record(phase + "Inner", journal.inner)
        r.record(phase + "Outer", journal.outer)
        r.record(phase + "BodyValues", journal.bodyValues)
        r.record(phase + "BodyCount", journal.bodyValues.count)
    }
    capture("attach")
    window.layoutIfNeeded()
    capture("layout")
    ProbeRunLoop.run(for: 0.06)
    capture("turn")
    r.snapshotCurrent("tree", host.view)
    ProbeRunLoop.run(for: 0.04)
    capture("late")
    r.record("finalValue", journal.bodyValues.last)
}
