// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_hoverStyle(_ r: Recorder) {
    let _: (UIView) -> UIHoverStyle? = { $0.hoverStyle }
    let _: (UIView, UIHoverStyle?) -> Void = { $0.hoverStyle = $1 }
    r.record("compiled", true)
}
