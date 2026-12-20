// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_compile_UIFont_copy_with(_ r: Recorder) {
    let _: (UIFont, NSZone?) -> Any = { $0.copy(with: $1) }
    r.record("compiled", true)
}
