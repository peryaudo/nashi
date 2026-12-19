// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_contentAlignmentPoint(_ r: Recorder) {
    let _: (UIScrollView) -> CGPoint = { $0.contentAlignmentPoint }
    let _: (UIScrollView, CGPoint) -> Void = { $0.contentAlignmentPoint = $1 }
    r.record("compiled", true)
}
