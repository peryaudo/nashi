// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_minimumContentSizeCategory(_ r: Recorder) {
    let _: (UIView) -> UIContentSizeCategory? = { $0.minimumContentSizeCategory }
    let _: (UIView, UIContentSizeCategory?) -> Void = { $0.minimumContentSizeCategory = $1 }
    r.record("compiled", true)
}
