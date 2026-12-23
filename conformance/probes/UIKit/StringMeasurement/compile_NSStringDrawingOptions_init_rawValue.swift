// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_StringMeasurement_compile_NSStringDrawingOptions_init_rawValue(_ r: Recorder) {
    let _: (Int) -> NSStringDrawingOptions = { NSStringDrawingOptions(rawValue: $0) }
    r.record("compiled", true)
}
