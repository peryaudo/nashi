// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_compile_UIFontDescriptor_variants(_ r: Recorder) {
    let _: (UIFontDescriptor, [UIFontDescriptor.AttributeName: Any]) -> UIFontDescriptor = { $0.addingAttributes($1) }
    let _: (UIFontDescriptor, UIFontDescriptor.SystemDesign) -> UIFontDescriptor? = { $0.withDesign($1) }
    let _: (UIFontDescriptor, String) -> UIFontDescriptor = { $0.withFamily($1) }
    let _: (UIFontDescriptor, String) -> UIFontDescriptor = { $0.withFace($1) }
    let _: (UIFontDescriptor, CGAffineTransform) -> UIFontDescriptor = { $0.withMatrix($1) }
    let _: (UIFontDescriptor, CGFloat) -> UIFontDescriptor = { $0.withSize($1) }

    r.record("compiled", true)
}
