// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_contentOffset(_ r: Recorder) {
    let _: (UIScrollView) -> CGPoint = { $0.contentOffset }
    let _: (UIScrollView, CGPoint) -> Void = { $0.contentOffset = $1 }
    r.record("compiled", true)
}
