// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_tag(_ r: Recorder) {
    let _: (UIView) -> Int = { $0.tag }
    let _: (UIView, Int) -> Void = { $0.tag = $1 }
    r.record("compiled", true)
}
