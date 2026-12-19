// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITouch_TouchType_pencil(_ r: Recorder) {
    let _: () -> UITouch.TouchType = { UITouch.TouchType.pencil }
    r.record("compiled", true)
}
