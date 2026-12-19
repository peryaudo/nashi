// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_type_UIView_Invalidations_Tuple(_ r: Recorder) {
    let _: UIView.Invalidations.Tuple<UIView.Invalidations.Layout, UIView.Invalidations.Display>.Type = UIView.Invalidations.Tuple<UIView.Invalidations.Layout, UIView.Invalidations.Display>.self
    r.record("compiled", true)
}
