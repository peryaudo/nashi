// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_isEqual(_ r: Recorder) {
    let _: (UIFont, Any?) -> Bool = { $0.isEqual($1) }
    r.record("compiled", true)
}
