// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_lineHeight(_ r: Recorder) {
    let _: (UIFont) -> CGFloat = { $0.lineHeight }
    r.record("compiled", true)
}
