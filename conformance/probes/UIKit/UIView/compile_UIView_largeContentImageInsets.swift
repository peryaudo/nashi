// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_largeContentImageInsets(_ r: Recorder) {
    let _: (UIView) -> UIEdgeInsets = { $0.largeContentImageInsets }
    let _: (UIView, UIEdgeInsets) -> Void = { $0.largeContentImageInsets = $1 }
    r.record("compiled", true)
}
