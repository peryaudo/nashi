// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
private final class Journal { var values: [String: String] = [:] }
private struct Reader: View {
    let journal: Journal
    @Environment(\.colorScheme) private var scheme
    @Environment(\.layoutDirection) private var direction
    @Environment(\.sizeCategory) private var size
    @Environment(\.accessibilityEnabled) private var accessibility
    @Environment(\.locale) private var locale
    var body: some View {
        journal.values = [
            "scheme": scheme == .dark ? "dark" : "light",
            "direction": direction == .rightToLeft ? "rtl" : "ltr",
            "size": String(describing: size), "accessibility": String(accessibility),
            "locale": locale.identifier
        ]
        return Color.clear
    }
}

@MainActor
func probe_SwiftUI_ViewCore_environment_standard_values(_ r: Recorder) {
    let bare = EnvironmentValues()
    r.record("bareScheme", bare.colorScheme == .dark ? "dark" : "light")
    r.record("bareDirection", bare.layoutDirection == .rightToLeft ? "rtl" : "ltr")
    r.record("bareSize", String(describing: bare.sizeCategory))
    r.record("bareAccessibility", bare.accessibilityEnabled)
    let journal = Journal()
    let host = UIHostingController(rootView: Reader(journal: journal).environment(\.locale, Locale(identifier: "en_US_POSIX")))
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    r.record("mounted", journal.values)
    r.snapshotCurrent("tree", host.view)
}
