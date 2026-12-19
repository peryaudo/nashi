// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_frame(_ r: Recorder) {
    let _: (UIView) -> CGRect = { $0.frame }
    let _: (UIView, CGRect) -> Void = { $0.frame = $1 }
    r.record("compiled", true)
}
