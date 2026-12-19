// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_compile_UIScrollView_bouncesZoom(_ r: Recorder) {
    let _: (UIScrollView) -> Bool = { $0.bouncesZoom }
    let _: (UIScrollView, Bool) -> Void = { $0.bouncesZoom = $1 }
    r.record("compiled", true)
}
