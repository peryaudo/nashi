// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_NSString_size_withAttributes(_ r: Recorder) {
    let _: (NSString, [NSAttributedString.Key: Any]?) -> CGSize = { $0.size(withAttributes: $1) }
    r.record("compiled", true)
}
