// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIEvent_touches_for_window(_ r: Recorder) {
    let _: (UIEvent, UIWindow) -> Set<UITouch>? = { object, arg0 in object.touches(for: arg0) }
    r.record("compiled", true)
}
