// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
private final class Journal {
    var flags: [String: Bool] = [:]
    var traits: [String: String] = [:]
    var bodyCount = 0
}

private struct Reader: View {
    let journal: Journal
    @Environment(\.locale) private var locale
    @Environment(\.colorScheme) private var scheme
    @Environment(\.layoutDirection) private var direction
    var body: some View {
        journal.bodyCount += 1
        journal.flags["localeEqualsCurrent"] = locale == Locale.current
        journal.flags["localeIdentifierEmpty"] = locale.identifier.isEmpty
        journal.traits["scheme"] = scheme == .dark ? "dark" : "light"
        journal.traits["direction"] = direction == .rightToLeft ? "rtl" : "ltr"
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_ViewCore_environment_default_locale_and_traits(_ r: Recorder) {
    let bare = EnvironmentValues()
    r.record("bareLocaleEqualsCurrent", bare.locale == Locale.current)
    r.record("bareLocaleIdentifierEmpty", bare.locale.identifier.isEmpty)
    for step in 0..<2 {
        let journal = Journal()
        let host = UIHostingController(rootView: Reader(journal: journal))
        let window = UIWindow(frame: UIScreen.main.bounds)
        defer { window.isHidden = true; window.rootViewController = nil }
        if step == 1 {
            window.overrideUserInterfaceStyle = .dark
            host.view.semanticContentAttribute = .forceRightToLeft
        }
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        let key = String(step)
        r.record("flags" + key, journal.flags)
        r.record("traits" + key, journal.traits)
        r.record("bodyCount" + key, journal.bodyCount)
        r.snapshotCurrent("tree" + key, host.view)
    }
}
