// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_init_descriptor_size(_ r: Recorder) {
    let _: (UIFontDescriptor, CGFloat) -> UIFont = UIFont.init(descriptor:size:)
    r.record("compiled", true)
}
