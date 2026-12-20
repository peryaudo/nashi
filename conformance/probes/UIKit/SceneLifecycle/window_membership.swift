// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_window_membership(_ r: Recorder) {
    let scenes = UIApplication.shared.connectedScenes
    r.record("sceneCount", scenes.count)
    guard scenes.count == 1, let scene = scenes.first as? UIWindowScene else { return }
    let window = UIWindow(windowScene: scene)
    defer { window.isHidden = true; window.rootViewController = nil }
    func record(_ label: String) {
        r.record(label, [window.isHidden, window.isKeyWindow, window.windowScene === scene,
                         scene.windows.contains { $0 === window }])
    }
    let frame = window.frame
    r.record("frame", [Double(frame.origin.x), Double(frame.origin.y),
                       Double(frame.size.width), Double(frame.size.height)], as: .geometry)
    record("initial")
    window.isHidden = false
    record("shown")
    window.isHidden = true
    record("hidden")
}
