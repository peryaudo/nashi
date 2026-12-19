// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_withAlphaComponent(_ r: Recorder) {
    let _: (UIColor, CGFloat) -> UIColor = { $0.withAlphaComponent($1) }
    r.record("compiled", true)
}
