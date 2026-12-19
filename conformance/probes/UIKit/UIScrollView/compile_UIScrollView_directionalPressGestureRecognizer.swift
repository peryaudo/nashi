// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_directionalPressGestureRecognizer(_ r: Recorder) {
    let _: (UIScrollView) -> UIGestureRecognizer = { $0.directionalPressGestureRecognizer }
    r.record("compiled", true)
}
