// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIAccessibility_isOnOffSwitchLabelsEnabled(_ r: Recorder) {
    let _: () -> Bool = { UIAccessibility.isOnOffSwitchLabelsEnabled }
    r.record("compiled", true)
}
