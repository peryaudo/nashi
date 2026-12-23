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
    var bodies = 0
    var deliveries = 0
    var lastDelivered = -1
    var writes = 0
}

private struct Root: View {
    let journal: Journal
    @State private var value = 1
    var body: some View {
        journal.bodies += 1
        return Color.clear.preference(key: Key.self, value: value)
            .onPreferenceChange(Key.self) { next in
                journal.deliveries += 1
                journal.lastDelivered = next
                if journal.writes < 5000 {
                    journal.writes += 1
                    value = next + 1
                }
            }
    }
}

@MainActor
func probe_SwiftUI_ViewCore_preference_feedback_five_thousand(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Root(journal: journal))
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = host
    window.makeKeyAndVisible()
    func capture(_ phase: String) {
        r.record(phase + "BodyCount", journal.bodies)
        r.record(phase + "DeliveryCount", journal.deliveries)
        r.record(phase + "Writes", journal.writes)
        r.record(phase + "LastDelivered", journal.lastDelivered)
    }
    capture("attach")
    window.layoutIfNeeded()
    capture("layout")
    for turn in 0..<5 {
        ProbeRunLoop.run(for: 0.035)
        capture("turn" + String(turn))
    }
}
