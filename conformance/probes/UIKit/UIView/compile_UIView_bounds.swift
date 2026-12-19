// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_bounds(_ r: Recorder) {
    let _: (UIView) -> CGRect = { $0.bounds }
    let _: (UIView, CGRect) -> Void = { $0.bounds = $1 }
    r.record("compiled", true)
}
