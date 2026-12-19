// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITouch_TouchType_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UITouch.TouchType? = { arg0 in UITouch.TouchType(rawValue: arg0) }
    r.record("compiled", true)
}
