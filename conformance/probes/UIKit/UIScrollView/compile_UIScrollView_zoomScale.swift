// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_zoomScale(_ r: Recorder) {
    let _: (UIScrollView) -> CGFloat = { $0.zoomScale }
    let _: (UIScrollView, CGFloat) -> Void = { $0.zoomScale = $1 }
    r.record("compiled", true)
}
