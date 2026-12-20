// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_monospacedDigitSystemFont_ofSize_weight(_ r: Recorder) {
    let _: (CGFloat, UIFont.Weight) -> UIFont = UIFont.monospacedDigitSystemFont(ofSize:weight:)
    r.record("compiled", true)
}
