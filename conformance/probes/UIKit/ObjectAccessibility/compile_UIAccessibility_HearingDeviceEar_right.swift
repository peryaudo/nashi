// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIAccessibility_HearingDeviceEar_right(_ r: Recorder) {
    let _: () -> UIAccessibility.HearingDeviceEar = { UIAccessibility.HearingDeviceEar.right }
    r.record("compiled", true)
}
