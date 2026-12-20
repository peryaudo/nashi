// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_frame_window_scene(_ r: Recorder) {
    let scenes = UIApplication.shared.connectedScenes
    r.record("sceneCount", scenes.count)
    guard scenes.count == 1, let scene = scenes.first as? UIWindowScene else { return }
    let original = scene.keyWindow
    let window = UIWindow(frame: CGRect(x: 7, y: 9, width: 80, height: 60))
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
    }
    r.record("before", [window.windowScene == nil, window.windowScene === scene])
    window.makeKeyAndVisible()
    r.record("after", [window.windowScene == nil, window.windowScene === scene])
}
