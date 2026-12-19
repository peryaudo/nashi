// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_UIResponder_next(_ r: Recorder) {
    let _: (UIResponder) -> UIResponder? = { object in object.next }
    r.record("compiled", true)
}
