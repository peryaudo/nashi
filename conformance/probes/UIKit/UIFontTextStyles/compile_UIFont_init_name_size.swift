// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_init_name_size(_ r: Recorder) {
    let _: (String, CGFloat) -> UIFont? = UIFont.init(name:size:)
    r.record("compiled", true)
}
