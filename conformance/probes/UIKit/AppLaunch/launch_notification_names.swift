// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_launch_notification_names(_ r: Recorder) {
    r.record("finish", UIApplication.didFinishLaunchingNotification.rawValue)
    r.record("active", UIApplication.didBecomeActiveNotification.rawValue)
}
