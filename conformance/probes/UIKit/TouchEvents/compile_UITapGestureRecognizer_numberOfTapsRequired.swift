// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITapGestureRecognizer_numberOfTapsRequired(_ r: Recorder) {
    let _: (UITapGestureRecognizer) -> Int = { object in object.numberOfTapsRequired }
    let _: (UITapGestureRecognizer, Int) -> Void = { object, value in object.numberOfTapsRequired = value }
    r.record("compiled", true)
}
