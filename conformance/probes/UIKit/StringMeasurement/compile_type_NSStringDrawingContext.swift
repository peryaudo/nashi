// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_StringMeasurement_compile_type_NSStringDrawingContext(_ r: Recorder) {
    let _: NSStringDrawingContext.Type = NSStringDrawingContext.self
    r.record("compiled", true)
}
