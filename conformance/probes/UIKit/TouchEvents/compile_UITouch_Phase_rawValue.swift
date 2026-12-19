// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITouch_Phase_rawValue(_ r: Recorder) {
    let _: (UITouch.Phase) -> Int = { object in object.rawValue }
    r.record("compiled", true)
}
