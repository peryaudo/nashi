// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_UIFontDescriptor_compile_UIFontDescriptor_queries(_ r: Recorder) {
    let _: (UIFontDescriptor, Set<UIFontDescriptor.AttributeName>?) -> [UIFontDescriptor] = {
        $0.matchingFontDescriptors(withMandatoryKeys: $1)
    }
    let _: (UIFontDescriptor) -> [UIFontDescriptor.AttributeName: Any] = { $0.fontAttributes }
    let _: (UIFontDescriptor) -> CGAffineTransform = { $0.matrix }
    let _: (UIFontDescriptor, UIFontDescriptor.AttributeName) -> Any? = { $0.object(forKey: $1) }

    r.record("compiled", true)
}
