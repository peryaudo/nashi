// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_StringMeasurement_compile_NSStringDrawingOptions_rawValue(_ r: Recorder) {
    let _: (NSStringDrawingOptions) -> Int = { $0.rawValue }
    r.record("compiled", true)
}
