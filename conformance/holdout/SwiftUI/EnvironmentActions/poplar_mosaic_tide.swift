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
func probe_SwiftUI_EnvironmentActions_poplar_mosaic_tide(_ r: Recorder) {
    let journal = Journal()
    let root = HStack {
        SchemeReader(journal: journal, name: "one").preferredColorScheme(.light).preferredColorScheme(.dark)
        SchemeReader(journal: journal, name: "two")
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
    r.record("windowStyle", window.traitCollection.userInterfaceStyle.rawValue)
    r.record("viewStyle", host.view.traitCollection.userInterfaceStyle.rawValue)
}
