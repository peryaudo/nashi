// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_StringMeasurement_compile_NSStringDrawingContext_actualScaleFactor(_ r: Recorder) {
    let _: (NSStringDrawingContext) -> CGFloat = { $0.actualScaleFactor }
    r.record("compiled", true)
}
