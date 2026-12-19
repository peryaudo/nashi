// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_systemLayoutSizeFitting_withHorizontalFittingPriority_verticalFittingPriority(_ r: Recorder) {
    let _: (UIView, CGSize, UILayoutPriority, UILayoutPriority) -> CGSize = { $0.systemLayoutSizeFitting($1, withHorizontalFittingPriority: $2, verticalFittingPriority: $3) }
    r.record("compiled", true)
}
