// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_Invalidating_init_wrappedValue_1(_ r: Recorder) {
    let _: (Int, UIView.Invalidations.Layout) -> UIView.Invalidating<Int, UIView.Invalidations.Layout> = { UIView.Invalidating(wrappedValue: $0, $1) }
    r.record("compiled", true)
}
