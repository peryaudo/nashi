// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_connected_scenes_holds_window_scene(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.isHidden = false
    defer { window.isHidden = true }
    let scenes = UIApplication.shared.connectedScenes
    r.record("hasWindowScene", window.windowScene != nil)
    r.record("contained", scenes.contains { $0 === window.windowScene })
    r.record("count", scenes.count)
}
