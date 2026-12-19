// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIResponder_touchesCancelled_with(_ r: Recorder) {
    let _: (UIResponder, Set<UITouch>, UIEvent?) -> Void = { object, arg0, arg1 in object.touchesCancelled(arg0, with: arg1) }
    r.record("compiled", true)
}
