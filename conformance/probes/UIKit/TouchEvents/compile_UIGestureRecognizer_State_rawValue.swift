// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_State_rawValue(_ r: Recorder) {
    let _: (UIGestureRecognizer.State) -> Int = { object in object.rawValue }
    r.record("compiled", true)
}
