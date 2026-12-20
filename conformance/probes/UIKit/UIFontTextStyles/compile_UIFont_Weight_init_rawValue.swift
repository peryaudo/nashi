// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_Weight_init_rawValue(_ r: Recorder) {
    let _: (CGFloat) -> UIFont.Weight = UIFont.Weight.init(rawValue:)
    r.record("compiled", true)
}
