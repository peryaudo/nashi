// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_type_UIGestureRecognizer(_ r: Recorder) {
    let _: NSObject.Type = UIGestureRecognizer.self
    r.record("compiled", true)
}
