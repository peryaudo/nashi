// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_StringMeasurement_compile_NSStringDrawingContext_totalBounds(_ r: Recorder) {
    let _: (NSStringDrawingContext) -> CGRect = { $0.totalBounds }
    r.record("compiled", true)
}
