// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_isHighlighted(_ r: Recorder) {
    let _: (UIImageView) -> Bool = { $0.isHighlighted }
    let _: (UIImageView, Bool) -> Void = { $0.isHighlighted = $1 }
    r.record("compiled", true)
}
