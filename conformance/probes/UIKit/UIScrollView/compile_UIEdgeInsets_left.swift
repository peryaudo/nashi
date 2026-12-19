// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIEdgeInsets_left(_ r: Recorder) {
    let _: (UIEdgeInsets) -> CGFloat = { $0.left }
    let _: (inout UIEdgeInsets, CGFloat) -> Void = { $0.left = $1 }
    r.record("compiled", true)
}
