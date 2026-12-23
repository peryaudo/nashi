// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_StringMeasurement_compile_NSAttributedString_boundingRect(_ r: Recorder) {
    let _: (NSAttributedString, CGSize, NSStringDrawingOptions, NSStringDrawingContext?) -> CGRect = {
        $0.boundingRect(with: $1, options: $2, context: $3)
    }
    let _: (NSAttributedString, CGSize) -> CGRect = { $0.boundingRect(with: $1, context: nil) }
    r.record("compiled", true)
}
