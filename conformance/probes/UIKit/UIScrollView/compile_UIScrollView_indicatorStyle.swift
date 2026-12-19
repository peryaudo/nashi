// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_indicatorStyle(_ r: Recorder) {
    let _: (UIScrollView) -> UIScrollView.IndicatorStyle = { $0.indicatorStyle }
    let _: (UIScrollView, UIScrollView.IndicatorStyle) -> Void = { $0.indicatorStyle = $1 }
    r.record("compiled", true)
}
