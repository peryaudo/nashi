// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_minimumZoomScale(_ r: Recorder) {
    let _: (UIScrollView) -> CGFloat = { $0.minimumZoomScale }
    let _: (UIScrollView, CGFloat) -> Void = { $0.minimumZoomScale = $1 }
    r.record("compiled", true)
}
