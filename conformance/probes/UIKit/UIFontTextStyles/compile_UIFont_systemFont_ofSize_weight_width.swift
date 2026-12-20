// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_systemFont_ofSize_weight_width(_ r: Recorder) {
    let _: (CGFloat, UIFont.Weight, UIFont.Width) -> UIFont = UIFont.systemFont(ofSize:weight:width:)
    r.record("compiled", true)
}
