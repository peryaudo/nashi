// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_systemFont_ofSize(_ r: Recorder) {
    let _: (CGFloat) -> UIFont = UIFont.systemFont(ofSize:)
    r.record("compiled", true)
}
