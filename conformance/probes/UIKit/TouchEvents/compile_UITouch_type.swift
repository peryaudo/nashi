// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITouch_type(_ r: Recorder) {
    let _: (UITouch) -> UITouch.TouchType = { object in object.type }
    r.record("compiled", true)
}
