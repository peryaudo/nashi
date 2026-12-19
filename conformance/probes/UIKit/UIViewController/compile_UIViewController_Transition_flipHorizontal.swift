// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_Transition_flipHorizontal(_ r: Recorder) {
    let _: () -> UIViewController.Transition = { UIViewController.Transition.flipHorizontal }
    r.record("compiled", true)
}
