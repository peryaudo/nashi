// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_flashScrollIndicators(_ r: Recorder) {
    let _: (UIScrollView) -> Void = { $0.flashScrollIndicators() }
    r.record("compiled", true)
}
