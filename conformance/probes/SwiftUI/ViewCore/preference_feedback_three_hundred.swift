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
    var deliveries: [Int] = []
    var bodyValues: [Int] = []
    var writes = 0
}

private struct Root: View {
    let journal: Journal
    @State private var value = 1
    var body: some View {
        journal.bodyValues.append(value)
        return Color.clear.preference(key: Key.self, value: value)
            .onPreferenceChange(Key.self) { next in
                journal.deliveries.append(next)
                if journal.writes < 300 {
                    journal.writes += 1
                    value = next + 1
                }
            }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_preference_feedback_three_hundred(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Root(journal: journal))
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = host
    window.makeKeyAndVisible()
    func capture(_ phase: String) {
        r.record(phase + "BodyCount", journal.bodyValues.count)
        r.record(phase + "BodyValues", journal.bodyValues)
        r.record(phase + "DeliveryCount", journal.deliveries.count)
        r.record(phase + "Deliveries", journal.deliveries)
        r.record(phase + "Writes", journal.writes)
    }
    capture("attach")
    window.layoutIfNeeded()
    capture("layout")
    for turn in 0..<3 {
        ProbeRunLoop.run(for: 0.035)
        capture("turn" + String(turn))
    }
    r.snapshotCurrent("tree", host.view)
    capture("afterSnapshot")
}
