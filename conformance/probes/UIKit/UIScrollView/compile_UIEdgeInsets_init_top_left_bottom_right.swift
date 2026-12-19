// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIEdgeInsets_init_top_left_bottom_right(_ r: Recorder) {
    let _: (CGFloat, CGFloat, CGFloat, CGFloat) -> UIEdgeInsets = { UIEdgeInsets(top: $0, left: $1, bottom: $2, right: $3) }
    r.record("compiled", true)
}
