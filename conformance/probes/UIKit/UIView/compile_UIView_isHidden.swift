// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_isHidden(_ r: Recorder) {
    let _: (UIView) -> Bool = { $0.isHidden }
    let _: (UIView, Bool) -> Void = { $0.isHidden = $1 }
    r.record("compiled", true)
}
