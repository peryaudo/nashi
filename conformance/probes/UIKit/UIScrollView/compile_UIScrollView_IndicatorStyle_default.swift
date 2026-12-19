// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_IndicatorStyle_default(_ r: Recorder) {
    let _: UIScrollView.IndicatorStyle = UIScrollView.IndicatorStyle.`default`
    r.record("compiled", true)
}
