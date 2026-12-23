// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_scene_collection_after_extra_windows(_ r: Recorder) {
    let before = UIApplication.shared.connectedScenes
    let windows = [UIWindow(), UIWindow()]
    windows.forEach { $0.isHidden = false }
    defer { windows.forEach { $0.isHidden = true } }
    let after = UIApplication.shared.connectedScenes
    r.record("unchanged", before == after)
    r.record("shareScene", windows.map { window in after.contains { $0 === window.windowScene } })
}
