// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_StringMeasurement_compile_NSString_boundingRect(_ r: Recorder) {
    let _: (NSString, CGSize, NSStringDrawingOptions, [NSAttributedString.Key: Any]?, NSStringDrawingContext?) -> CGRect = {
        $0.boundingRect(with: $1, options: $2, attributes: $3, context: $4)
    }
    let _: (NSString, CGSize) -> CGRect = { $0.boundingRect(with: $1, context: nil) }
    r.record("compiled", true)
}
