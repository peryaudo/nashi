// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIWindow_sendEvent(_ r: Recorder) {
    let _: (UIWindow, UIEvent) -> Void = { object, arg0 in object.sendEvent(arg0) }
    r.record("compiled", true)
}
