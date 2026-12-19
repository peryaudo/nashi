// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_anchorPoint(_ r: Recorder) {
    let _: (UIView) -> CGPoint = { $0.anchorPoint }
    let _: (UIView, CGPoint) -> Void = { $0.anchorPoint = $1 }
    r.record("compiled", true)
}
