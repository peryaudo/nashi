// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIApplication_willResignActiveNotification(_ r: Recorder) {
    let _: () -> Notification.Name = { UIApplication.willResignActiveNotification }
    r.record("compiled", true)
}
