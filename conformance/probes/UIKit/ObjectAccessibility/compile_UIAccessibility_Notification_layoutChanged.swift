// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIAccessibility_Notification_layoutChanged(_ r: Recorder) {
    let _: @Sendable () -> UIAccessibility.Notification = { UIAccessibility.Notification.layoutChanged }
    r.record("compiled", true)
}
