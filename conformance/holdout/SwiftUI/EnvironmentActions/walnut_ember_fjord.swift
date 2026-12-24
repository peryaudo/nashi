// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Journal {
    var events: [String] = []
    var opened: OpenURLAction?
}

private struct Opener: View {
    let journal: Journal
    @Environment(\.openURL) private var openURL

    var body: some View {
        journal.opened = openURL
        return Color.red.frame(width: 48, height: 22)
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_walnut_ember_fjord(_ r: Recorder) {
    let journal = Journal()
    let kept = OpenURLAction { url in
        journal.events.append("handler:" + url.absoluteString)
        return .handled
    }
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = UIHostingController(rootView: Opener(journal: journal).environment(\.openURL, kept))
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.10)
    for (label, text) in [("first", "nashi-elsewhere://path/a?q=1"), ("second", "nashi-elsewhere://path/b#tail")] {
        guard let action = journal.opened, let url = URL(string: text) else { break }
        journal.events = []
        action(url) { accepted in journal.events.append("completion:" + String(accepted)) }
        r.record(label + "Immediate", journal.events)
        ProbeRunLoop.run(for: 0.20)
        r.record(label + "Settled", journal.events)
    }
}
