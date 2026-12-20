// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> UIFont? = UIFont.init(coder:)
    r.record("compiled", true)
}
