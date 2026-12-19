// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_automaticallyAdjustsScrollIndicatorInsets(_ r: Recorder) {
    let _: (UIScrollView) -> Bool = { $0.automaticallyAdjustsScrollIndicatorInsets }
    let _: (UIScrollView, Bool) -> Void = { $0.automaticallyAdjustsScrollIndicatorInsets = $1 }
    r.record("compiled", true)
}
