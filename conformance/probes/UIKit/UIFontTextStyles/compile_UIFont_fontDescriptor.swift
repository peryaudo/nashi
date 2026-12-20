// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_fontDescriptor(_ r: Recorder) {
    let _: (UIFont) -> UIFontDescriptor = { $0.fontDescriptor }
    r.record("compiled", true)
}
