// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_AppScene_transparent_nested_shelter(_ r: Recorder) {
    let scenes = UIApplication.shared.connectedScenes
    guard scenes.count == 1, let scene = scenes.first as? UIWindowScene else {
        r.record("singleWindowScene", false)
        return
    }
    r.record("singleWindowScene", true)
    let original = scene.keyWindow
    let window = UIWindow(windowScene: scene)
    let host = UIHostingController(rootView: Color.clear)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.turn(2)
    r.record("key", window.isKeyWindow)
    r.record("visible", !window.isHidden)
    r.record("correctScene", window.windowScene === scene)
    r.record("correctRoot", window.rootViewController === host)
    r.record("attached", host.view.window === window)
    r.record("children", window.subviews.count)
    r.snapshotCurrent("structure", window)
}
