// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_backgroundColor(_ r: Recorder) {
    let _: (UIView) -> UIColor? = { $0.backgroundColor }
    let _: (UIView, UIColor?) -> Void = { $0.backgroundColor = $1 }
    r.record("compiled", true)
}
