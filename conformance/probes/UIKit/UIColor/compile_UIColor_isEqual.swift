// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_isEqual(_ r: Recorder) {
    let _: (UIColor, Any?) -> Bool = { $0.isEqual($1) }
    r.record("compiled", true)
}
