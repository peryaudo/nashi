// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_compile_UIFontDescriptor_creation(_ r: Recorder) {
    let _: ([UIFontDescriptor.AttributeName: Any]) -> UIFontDescriptor = { UIFontDescriptor(fontAttributes: $0) }
    let _: () -> UIFontDescriptor = { UIFontDescriptor() }
    let _: (String, CGFloat) -> UIFontDescriptor = { UIFontDescriptor(name: $0, size: $1) }
    let _: (String, CGAffineTransform) -> UIFontDescriptor = { UIFontDescriptor(name: $0, matrix: $1) }
    let _: (UIFont.TextStyle) -> UIFontDescriptor = { UIFontDescriptor.preferredFontDescriptor(withTextStyle: $0) }
    let _: (UIFont.TextStyle, UITraitCollection?) -> UIFontDescriptor = {
        UIFontDescriptor.preferredFontDescriptor(withTextStyle: $0, compatibleWith: $1)
    }

    r.record("compiled", true)
}
