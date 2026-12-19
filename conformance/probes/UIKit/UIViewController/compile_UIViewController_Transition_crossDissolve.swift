// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_Transition_crossDissolve(_ r: Recorder) {
    let _: () -> UIViewController.Transition = { UIViewController.Transition.crossDissolve }
    r.record("compiled", true)
}
