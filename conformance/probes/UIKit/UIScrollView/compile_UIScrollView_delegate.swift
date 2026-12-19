// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_delegate(_ r: Recorder) {
    let _: (UIScrollView) -> (any UIScrollViewDelegate)? = { $0.delegate }
    let _: (UIScrollView, (any UIScrollViewDelegate)?) -> Void = { $0.delegate = $1 }
    r.record("compiled", true)
}
