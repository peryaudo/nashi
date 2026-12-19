// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIEdgeInsets_top(_ r: Recorder) {
    let _: (UIEdgeInsets) -> CGFloat = { $0.top }
    let _: (inout UIEdgeInsets, CGFloat) -> Void = { $0.top = $1 }
    r.record("compiled", true)
}
