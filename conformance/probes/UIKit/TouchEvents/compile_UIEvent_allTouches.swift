// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIEvent_allTouches(_ r: Recorder) {
    let _: (UIEvent) -> Set<UITouch>? = { object in object.allTouches }
    r.record("compiled", true)
}
