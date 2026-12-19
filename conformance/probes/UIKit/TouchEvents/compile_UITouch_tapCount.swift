// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITouch_tapCount(_ r: Recorder) {
    let _: (UITouch) -> Int = { object in object.tapCount }
    r.record("compiled", true)
}
