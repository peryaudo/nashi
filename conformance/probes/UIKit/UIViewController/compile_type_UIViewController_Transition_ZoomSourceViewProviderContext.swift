// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_type_UIViewController_Transition_ZoomSourceViewProviderContext(_ r: Recorder) {
    let _: UIViewController.Transition.ZoomSourceViewProviderContext.Type = UIViewController.Transition.ZoomSourceViewProviderContext.self
    r.record("compiled", true)
}
