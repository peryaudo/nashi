// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITouch_gestureRecognizers(_ r: Recorder) {
    let _: (UITouch) -> [UIGestureRecognizer]? = { object in object.gestureRecognizers }
    r.record("compiled", true)
}
