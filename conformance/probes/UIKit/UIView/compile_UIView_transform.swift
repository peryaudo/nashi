// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_transform(_ r: Recorder) {
    let _: (UIView) -> CGAffineTransform = { $0.transform }
    let _: (UIView, CGAffineTransform) -> Void = { $0.transform = $1 }
    r.record("compiled", true)
}
