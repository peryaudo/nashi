// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_insertSubview_belowSubview(_ r: Recorder) {
    let _: (UIView, UIView, UIView) -> Void = { $0.insertSubview($1, belowSubview: $2) }
    r.record("compiled", true)
}
