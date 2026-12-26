// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIAccessibility_HearingDeviceEar_rawValue(_ r: Recorder) {
    let _: (UIAccessibility.HearingDeviceEar) -> UInt = { $0.rawValue }
    r.record("compiled", true)
}
