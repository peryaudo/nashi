// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_paired_paper_sequence(_ r: Recorder) {
    let scenes = UIApplication.shared.connectedScenes
    r.record("sceneCount", scenes.count)
    guard scenes.count == 1, let scene = scenes.first as? UIWindowScene else { return }
    let first = UIWindow(windowScene: scene)
    let second = UIWindow(windowScene: scene)
    defer { second.isHidden = true; first.isHidden = true }
    first.isHidden = false
    second.isHidden = false
    r.record("order", scene.windows.compactMap { window in
        if window === first { return "first" }
        if window === second { return "second" }
        return nil
    } as [String])
}
