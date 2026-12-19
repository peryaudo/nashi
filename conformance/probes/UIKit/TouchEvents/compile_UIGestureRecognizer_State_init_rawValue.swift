// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIGestureRecognizer_State_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UIGestureRecognizer.State? = { arg0 in UIGestureRecognizer.State(rawValue: arg0) }
    r.record("compiled", true)
}
