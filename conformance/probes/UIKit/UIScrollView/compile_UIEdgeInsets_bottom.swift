// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIEdgeInsets_bottom(_ r: Recorder) {
    let _: (UIEdgeInsets) -> CGFloat = { $0.bottom }
    let _: (inout UIEdgeInsets, CGFloat) -> Void = { $0.bottom = $1 }
    r.record("compiled", true)
}
