// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import QuartzCore
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var entries: [String] = []
}

private struct Root: View {
    let journal: Journal
    @State private var value = 0

    var body: some View {
        journal.entries.append("body:" + String(value))
        return Text("value " + String(value))
            .onAppear {
                journal.entries.append("appear")
                value = 1
            }
    }
}

@MainActor
func probe_SwiftUI_Updates_hosting_appear_write_on_flush(_ r: Recorder) {
    let journal = Journal()
    CATransaction.flush()
    let host = UIHostingController(rootView: Root(journal: journal))
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    window.rootViewController = host
    window.isHidden = false
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    r.record("shownLog", journal.entries)
    CATransaction.flush()
    r.record("firstNeedsLayout", host.view.layer.needsLayout())
    r.record("firstLog", journal.entries)
    CATransaction.flush()
    r.record("secondNeedsLayout", host.view.layer.needsLayout())
    r.record("secondLog", journal.entries)
}
