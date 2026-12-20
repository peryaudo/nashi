// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_AppScene_hosting_window_hierarchy(_ r: Recorder) {
    let scenes = UIApplication.shared.connectedScenes
    guard scenes.count == 1, let scene = scenes.first as? UIWindowScene else {
        r.record("singleWindowScene", false)
        return
    }
    r.record("singleWindowScene", true)
    let original = scene.keyWindow
    let window = UIWindow(windowScene: scene)
    let host = UIHostingController(rootView: EmptyView())
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.turn(3)
    r.record("isKey", window.isKeyWindow)
    r.record("visible", !window.isHidden)
    r.record("sameScene", window.windowScene === scene)
    r.record("sameRoot", window.rootViewController === host)
    r.record("attached", host.view.window === window)
    r.record("childCount", window.subviews.count)
    r.snapshotCurrent("hierarchy", window)
}
