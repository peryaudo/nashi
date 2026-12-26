// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIAccessibility_Notification_resumeAssistiveTechnology(_ r: Recorder) {
    let _: @Sendable () -> UIAccessibility.Notification = { UIAccessibility.Notification.resumeAssistiveTechnology }
    r.record("compiled", true)
}
