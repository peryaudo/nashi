// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_Invalidating_init_wrappedValue_10(_ r: Recorder) {
    let _: (Int, UIView.Invalidations.Layout, UIView.Invalidations.Layout, UIView.Invalidations.Layout, UIView.Invalidations.Layout, UIView.Invalidations.Layout, UIView.Invalidations.Layout, UIView.Invalidations.Layout, UIView.Invalidations.Layout, UIView.Invalidations.Layout, UIView.Invalidations.Layout) -> UIView.Invalidating<Int, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Layout, UIView.Invalidations.Layout>, UIView.Invalidations.Tuple<UIView.Invalidations.Layout, UIView.Invalidations.Layout>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Layout, UIView.Invalidations.Layout>, UIView.Invalidations.Tuple<UIView.Invalidations.Layout, UIView.Invalidations.Layout>>>, UIView.Invalidations.Tuple<UIView.Invalidations.Layout, UIView.Invalidations.Layout>>> = { UIView.Invalidating(wrappedValue: $0, $1, $2, $3, $4, $5, $6, $7, $8, $9, $10) }
    r.record("compiled", true)
}
