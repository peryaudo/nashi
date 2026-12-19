// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_Transition_ZoomOptions_InteractionContext_velocity(_ r: Recorder) {
    let _: (UIViewController.Transition.ZoomOptions.InteractionContext) -> CGVector = { $0.velocity }
    r.record("compiled", true)
}
