// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_buttonFontSize(_ r: Recorder) {
    let _: () -> CGFloat = { UIFont.buttonFontSize }
    r.record("compiled", true)
}
