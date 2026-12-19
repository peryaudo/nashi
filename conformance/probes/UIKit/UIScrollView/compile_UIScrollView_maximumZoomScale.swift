// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_maximumZoomScale(_ r: Recorder) {
    let _: (UIScrollView) -> CGFloat = { $0.maximumZoomScale }
    let _: (UIScrollView, CGFloat) -> Void = { $0.maximumZoomScale = $1 }
    r.record("compiled", true)
}
