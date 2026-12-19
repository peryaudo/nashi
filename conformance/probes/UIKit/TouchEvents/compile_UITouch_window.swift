// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UITouch_window(_ r: Recorder) {
    let _: (UITouch) -> UIWindow? = { object in object.window }
    r.record("compiled", true)
}
