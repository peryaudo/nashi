// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIApplication_sendAction_to_from_for(_ r: Recorder) {
    let _: (UIApplication, Selector, Any?, Any?, UIEvent?) -> Bool = { object, arg0, arg1, arg2, arg3 in object.sendAction(arg0, to: arg1, from: arg2, for: arg3) }
    r.record("compiled", true)
}
