// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_Transition_ZoomOptions_dimmingVisualEffect(_ r: Recorder) {
    let _: (UIViewController.Transition.ZoomOptions) -> UIBlurEffect? = { $0.dimmingVisualEffect }
    let _: (UIViewController.Transition.ZoomOptions, UIBlurEffect?) -> Void = { $0.dimmingVisualEffect = $1 }
    r.record("compiled", true)
}
