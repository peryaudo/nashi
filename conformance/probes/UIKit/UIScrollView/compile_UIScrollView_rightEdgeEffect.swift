// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_rightEdgeEffect(_ r: Recorder) {
    let _: (UIScrollView) -> UIScrollEdgeEffect = { $0.rightEdgeEffect }
    r.record("compiled", true)
}
