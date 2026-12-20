// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_notification_names(_ r: Recorder) {
    r.record("names", [UIScene.willConnectNotification.rawValue,
                       UIScene.willEnterForegroundNotification.rawValue,
                       UIScene.didActivateNotification.rawValue,
                       UIScene.willDeactivateNotification.rawValue,
                       UIApplication.willResignActiveNotification.rawValue])
}
