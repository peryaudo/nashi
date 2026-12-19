// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_Transition_ZoomOptions_dimmingColor(_ r: Recorder) {
    let _: (UIViewController.Transition.ZoomOptions) -> UIColor? = { $0.dimmingColor }
    let _: (UIViewController.Transition.ZoomOptions, UIColor?) -> Void = { $0.dimmingColor = $1 }
    r.record("compiled", true)
}
