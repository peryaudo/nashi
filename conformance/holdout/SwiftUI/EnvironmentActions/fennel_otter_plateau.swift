// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Journal {
    var seen: [String: [String]] = [:]
}

private struct SchemeReader: View {
    let journal: Journal
    let name: String
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        journal.seen[name, default: []].append(String(describing: scheme))
        return Color.blue.frame(width: 50, height: 30)
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_fennel_otter_plateau(_ r: Recorder) {
    let journal = Journal()
    let root = VStack {
        SchemeReader(journal: journal, name: "empty").preferredColorScheme(nil)
        SchemeReader(journal: journal, name: "bright").preferredColorScheme(.light)
        SchemeReader(journal: journal, name: "dim").preferredColorScheme(.dark)
    }
    let host = UIHostingController(rootView: root)
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.15)
    window.layoutIfNeeded()
    r.record("seen", journal.seen)
    r.record("windowOverride", window.overrideUserInterfaceStyle.rawValue)
    r.record("viewStyle", host.view.traitCollection.userInterfaceStyle.rawValue)
}
