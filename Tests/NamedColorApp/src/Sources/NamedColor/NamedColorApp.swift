// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

// Logs what UIColor(named:) gives for the color sets of the app's asset catalog and for a name it
// does not have.
@MainActor
func logNamedColors() {
    for name in ["Fixed", "Adaptive", "Absent"] {
        guard let color = UIColor(named: name) else {
            print("NASHI_LAUNCH: \(name) is nil")
            continue
        }
        for (label, style) in [("light", UIUserInterfaceStyle.light), ("dark", UIUserInterfaceStyle.dark)] {
            let quartz = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).cgColor
            let space = quartz.colorSpace?.name.map { $0 as String } ?? "no name"
            let components = (quartz.components ?? []).map { String(format: "%.6f", Double($0)) }
            print("NASHI_LAUNCH: \(name) \(label) \(space) \(components.joined(separator: " "))")
        }
    }
    print("NASHI_LAUNCH_ACTIVE")
    fflush(nil)
}

@main
struct NamedColorApp: App {
    var body: some Scene {
        WindowGroup {
            Color.clear.onAppear { logNamedColors() }
        }
    }
}
