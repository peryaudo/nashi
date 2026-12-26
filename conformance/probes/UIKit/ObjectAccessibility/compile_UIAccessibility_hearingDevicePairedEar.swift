// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIAccessibility_hearingDevicePairedEar(_ r: Recorder) {
    let _: () -> UIAccessibility.HearingDeviceEar = { UIAccessibility.hearingDevicePairedEar }
    r.record("compiled", true)
}
