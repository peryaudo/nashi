// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_maximumContentSizeCategory(_ r: Recorder) {
    let _: (UIView) -> UIContentSizeCategory? = { $0.maximumContentSizeCategory }
    let _: (UIView, UIContentSizeCategory?) -> Void = { $0.maximumContentSizeCategory = $1 }
    r.record("compiled", true)
}
