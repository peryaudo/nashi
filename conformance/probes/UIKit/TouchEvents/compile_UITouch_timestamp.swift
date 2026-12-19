// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITouch_timestamp(_ r: Recorder) {
    let _: (UITouch) -> TimeInterval = { object in object.timestamp }
    r.record("compiled", true)
}
