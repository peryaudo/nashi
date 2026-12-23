// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_StringMeasurement_compile_type_NSStringDrawingOptions(_ r: Recorder) {
    let _: NSStringDrawingOptions.Type = NSStringDrawingOptions.self
    r.record("compiled", true)
}
