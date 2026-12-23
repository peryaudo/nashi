// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_StringMeasurement_compile_NSStringDrawingOptions_usesDeviceMetrics(_ r: Recorder) {
    let _: () -> NSStringDrawingOptions = { NSStringDrawingOptions.usesDeviceMetrics }
    r.record("compiled", true)
}
