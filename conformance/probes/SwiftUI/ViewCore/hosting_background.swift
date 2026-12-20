// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_ViewCore_hosting_background(_ r: Recorder) {
    let host = UIHostingController(rootView: Color.red)
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    r.record("opaque", host.view.isOpaque)
    r.record("hasBackground", host.view.backgroundColor != nil)
    r.snapshotCurrent("tree", host.view)
}
