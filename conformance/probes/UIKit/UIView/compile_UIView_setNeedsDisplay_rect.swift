// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_setNeedsDisplay_rect(_ r: Recorder) {
    let _: (UIView, CGRect) -> Void = { $0.setNeedsDisplay($1) }
    r.record("compiled", true)
}
