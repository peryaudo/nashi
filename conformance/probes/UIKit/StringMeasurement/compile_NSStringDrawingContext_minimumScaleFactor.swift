// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_StringMeasurement_compile_NSStringDrawingContext_minimumScaleFactor(_ r: Recorder) {
    let _: (NSStringDrawingContext) -> CGFloat = { $0.minimumScaleFactor }
    let _: (NSStringDrawingContext, CGFloat) -> Void = { $0.minimumScaleFactor = $1 }
    r.record("compiled", true)
}
