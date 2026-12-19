// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_copy_with(_ r: Recorder) {
    let _: (UIColor, NSZone?) -> Any = { $0.copy(with: $1) }
    r.record("compiled", true)
}
