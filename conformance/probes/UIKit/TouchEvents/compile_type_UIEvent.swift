// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_compile_type_UIEvent(_ r: Recorder) {
    let _: NSObject.Type = UIEvent.self
    r.record("compiled", true)
}
