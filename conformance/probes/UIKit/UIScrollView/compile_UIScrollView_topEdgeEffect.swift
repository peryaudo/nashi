// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_topEdgeEffect(_ r: Recorder) {
    let _: (UIScrollView) -> UIScrollEdgeEffect = { $0.topEdgeEffect }
    r.record("compiled", true)
}
