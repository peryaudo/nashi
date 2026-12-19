// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_hitTest_with(_ r: Recorder) {
    let _: (UIView, CGPoint, UIEvent?) -> UIView? = { $0.hitTest($1, with: $2) }
    r.record("compiled", true)
}
