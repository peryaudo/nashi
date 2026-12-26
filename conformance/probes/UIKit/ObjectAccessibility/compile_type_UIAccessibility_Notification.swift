// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_type_UIAccessibility_Notification(_ r: Recorder) {
    let _: UIAccessibility.Notification.Type = UIAccessibility.Notification.self
    r.record("compiled", true)
}
