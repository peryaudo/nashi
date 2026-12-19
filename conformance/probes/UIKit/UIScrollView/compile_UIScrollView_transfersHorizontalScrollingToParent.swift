// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_transfersHorizontalScrollingToParent(_ r: Recorder) {
    let _: (UIScrollView) -> Bool = { $0.transfersHorizontalScrollingToParent }
    let _: (UIScrollView, Bool) -> Void = { $0.transfersHorizontalScrollingToParent = $1 }
    r.record("compiled", true)
}
