// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITouch_view(_ r: Recorder) {
    let _: (UITouch) -> UIView? = { object in object.view }
    r.record("compiled", true)
}
