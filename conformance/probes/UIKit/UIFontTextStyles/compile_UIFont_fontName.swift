// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_fontName(_ r: Recorder) {
    let _: (UIFont) -> String = { $0.fontName }
    r.record("compiled", true)
}
