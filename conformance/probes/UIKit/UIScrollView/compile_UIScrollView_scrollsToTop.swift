// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_scrollsToTop(_ r: Recorder) {
    let _: (UIScrollView) -> Bool = { $0.scrollsToTop }
    let _: (UIScrollView, Bool) -> Void = { $0.scrollsToTop = $1 }
    r.record("compiled", true)
}
