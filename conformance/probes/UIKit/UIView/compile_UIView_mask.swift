// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_mask(_ r: Recorder) {
    let _: (UIView) -> UIView? = { $0.mask }
    let _: (UIView, UIView?) -> Void = { $0.mask = $1 }
    r.record("compiled", true)
}
