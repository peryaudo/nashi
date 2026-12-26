// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_compile_UIAccessibility_HearingDeviceEar_init(_ r: Recorder) {
    let _: (UInt) -> UIAccessibility.HearingDeviceEar = { UIAccessibility.HearingDeviceEar(rawValue: $0) }
    r.record("compiled", true)
}
