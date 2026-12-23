// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_compile_UIFontDescriptor_Class(_ r: Recorder) {
    let _: (UIFontDescriptor.Class) -> Int = { $0 }
    r.record("compiled", true)
}
