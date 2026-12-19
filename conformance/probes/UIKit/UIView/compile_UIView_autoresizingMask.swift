// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_autoresizingMask(_ r: Recorder) {
    let _: (UIView) -> UIView.AutoresizingMask = { $0.autoresizingMask }
    let _: (UIView, UIView.AutoresizingMask) -> Void = { $0.autoresizingMask = $1 }
    r.record("compiled", true)
}
