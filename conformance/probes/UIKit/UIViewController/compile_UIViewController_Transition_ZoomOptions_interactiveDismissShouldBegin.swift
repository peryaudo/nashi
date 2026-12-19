// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_Transition_ZoomOptions_interactiveDismissShouldBegin(_ r: Recorder) {
    let _: (UIViewController.Transition.ZoomOptions) -> ((UIViewController.Transition.ZoomOptions.InteractionContext) -> Bool)? = { $0.interactiveDismissShouldBegin }
    let _: (UIViewController.Transition.ZoomOptions, ((UIViewController.Transition.ZoomOptions.InteractionContext) -> Bool)?) -> Void = { $0.interactiveDismissShouldBegin = $1 }
    r.record("compiled", true)
}
