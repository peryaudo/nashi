// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIScene_willConnectNotification(_ r: Recorder) {
    let _: () -> Notification.Name = { UIScene.willConnectNotification }
    r.record("compiled", true)
}
