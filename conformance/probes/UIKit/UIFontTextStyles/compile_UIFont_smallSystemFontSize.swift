// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_smallSystemFontSize(_ r: Recorder) {
    let _: () -> CGFloat = { UIFont.smallSystemFontSize }
    r.record("compiled", true)
}
