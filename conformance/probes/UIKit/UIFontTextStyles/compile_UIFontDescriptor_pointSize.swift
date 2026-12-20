// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFontDescriptor_pointSize(_ r: Recorder) {
    let _: (UIFontDescriptor) -> CGFloat = { $0.pointSize }
    r.record("compiled", true)
}
