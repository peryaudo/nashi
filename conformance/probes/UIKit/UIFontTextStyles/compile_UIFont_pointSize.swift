// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_pointSize(_ r: Recorder) {
    let _: (UIFont) -> CGFloat = { $0.pointSize }
    r.record("compiled", true)
}
