// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
func probe_SwiftUI_TextModifiers_selection_view_tree(_ r: Recorder) {
for (key, enabled) in [("enabled", true), ("disabled", false)] {
    let root = VStack {
        if enabled {
            Text(verbatim: "abc").textSelection(.enabled)
        } else {
            Text(verbatim: "abc").textSelection(.disabled)
        }
    }
    let host = UIHostingController(rootView: root)
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.02)
    r.snapshotCurrent(key, host.view)
    window.isHidden = true
    window.rootViewController = nil
}
}
