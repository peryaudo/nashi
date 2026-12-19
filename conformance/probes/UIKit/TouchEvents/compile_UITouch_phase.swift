// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITouch_phase(_ r: Recorder) {
    let _: (UITouch) -> UITouch.Phase = { object in object.phase }
    r.record("compiled", true)
}
