// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_type_UITouch_TouchType(_ r: Recorder) {
    let _: UITouch.TouchType.Type = UITouch.TouchType.self
    r.record("compiled", true)
}
