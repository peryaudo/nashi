// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_init_white_alpha(_ r: Recorder) {
    let _: (CGFloat, CGFloat) -> UIColor = UIColor.init(white:alpha:)
    r.record("compiled", true)
}
