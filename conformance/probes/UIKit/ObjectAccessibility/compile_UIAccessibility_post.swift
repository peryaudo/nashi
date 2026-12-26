// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIAccessibility_post(_ r: Recorder) {
    let _: (UIAccessibility.Notification, Any?) -> Void = { UIAccessibility.post(notification: $0, argument: $1) }
    r.record("compiled", true)
}
