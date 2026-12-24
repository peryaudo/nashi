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
private func logging(_ journal: Journal, _ name: String, _ result: OpenURLAction.Result) -> OpenURLAction {
    OpenURLAction { url in
        journal.events.append(name + ":" + url.absoluteString)
        return result
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_clover_summit_reef(_ r: Recorder) {
    let journal = Journal()
    let other = URL(string: "nashi-faraway://path/d")!
    let root = Opener(journal: journal)
        .environment(\.openURL, logging(journal, "near", .systemAction(other)))
        .environment(\.openURL, logging(journal, "middle", .discarded))
        .environment(\.openURL, logging(journal, "far", .handled))
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = UIHostingController(rootView: root)
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.10)
    guard let action = journal.opened, let url = URL(string: "nashi-elsewhere://path/e") else {
        r.record("missing", true)
        return
    }
    action(url) { accepted in journal.events.append("completion:" + String(accepted)) }
    r.record("immediate", journal.events)
    ProbeRunLoop.run(for: 0.20)
    r.record("settled", journal.events)
}
