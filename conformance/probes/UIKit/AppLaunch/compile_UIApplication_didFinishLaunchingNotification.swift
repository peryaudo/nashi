// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AppLaunch_compile_UIApplication_didFinishLaunchingNotification(_ r: Recorder) {
    let _: () -> Notification.Name = { UIApplication.didFinishLaunchingNotification }
    r.record("compiled", true)
}
