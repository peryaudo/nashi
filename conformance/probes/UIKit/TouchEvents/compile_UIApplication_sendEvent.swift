// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIApplication_sendEvent(_ r: Recorder) {
    let _: (UIApplication, UIEvent) -> Void = { object, arg0 in object.sendEvent(arg0) }
    r.record("compiled", true)
}
