// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIEdgeInsets_right(_ r: Recorder) {
    let _: (UIEdgeInsets) -> CGFloat = { $0.right }
    let _: (inout UIEdgeInsets, CGFloat) -> Void = { $0.right = $1 }
    r.record("compiled", true)
}
