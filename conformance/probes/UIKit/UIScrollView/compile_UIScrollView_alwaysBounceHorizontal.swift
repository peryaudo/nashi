// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_alwaysBounceHorizontal(_ r: Recorder) {
    let _: (UIScrollView) -> Bool = { $0.alwaysBounceHorizontal }
    let _: (UIScrollView, Bool) -> Void = { $0.alwaysBounceHorizontal = $1 }
    r.record("compiled", true)
}
