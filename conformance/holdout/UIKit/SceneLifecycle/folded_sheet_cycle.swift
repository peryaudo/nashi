// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_folded_sheet_cycle(_ r: Recorder) {
    let scenes = UIApplication.shared.connectedScenes
    r.record("sceneCount", scenes.count)
    guard scenes.count == 1, let scene = scenes.first as? UIWindowScene else { return }
    let original = scene.keyWindow
    let window = UIWindow(windowScene: scene)
    let controller = UIViewController()
    window.rootViewController = controller
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
    }
    window.frame = CGRect(x: 2, y: 3, width: 45, height: 58)
    func record(_ label: String) {
        r.record(label, [scene.windows.contains { $0 === window }, window.isHidden, window.isKeyWindow,
                         controller.viewIfLoaded?.superview != nil, window.windowScene === scene])
    }
    record("initial")
    window.windowScene = scene
    record("same")
    window.windowScene = nil
    record("detached")
    window.windowScene = scene
    record("reattached")
}
