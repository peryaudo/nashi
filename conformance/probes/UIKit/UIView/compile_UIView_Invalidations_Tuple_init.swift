// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_Invalidations_Tuple_init(_ r: Recorder) {
    let _: (UIView.Invalidations.Layout, UIView.Invalidations.Display) -> UIView.Invalidations.Tuple<UIView.Invalidations.Layout, UIView.Invalidations.Display> = { UIView.Invalidations.Tuple($0, $1) }
    r.record("compiled", true)
}
