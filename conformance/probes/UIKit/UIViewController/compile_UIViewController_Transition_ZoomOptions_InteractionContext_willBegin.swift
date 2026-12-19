// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_Transition_ZoomOptions_InteractionContext_willBegin(_ r: Recorder) {
    let _: (UIViewController.Transition.ZoomOptions.InteractionContext) -> Bool = { $0.willBegin }
    r.record("compiled", true)
}
