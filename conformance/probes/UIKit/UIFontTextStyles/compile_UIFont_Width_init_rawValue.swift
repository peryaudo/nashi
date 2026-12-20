// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_Width_init_rawValue(_ r: Recorder) {
    let _: (CGFloat) -> UIFont.Width = UIFont.Width.init(rawValue:)
    r.record("compiled", true)
}
