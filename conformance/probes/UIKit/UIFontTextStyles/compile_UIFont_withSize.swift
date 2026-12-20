// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_withSize(_ r: Recorder) {
    let _: (UIFont, CGFloat) -> UIFont = { $0.withSize($1) }
    r.record("compiled", true)
}
