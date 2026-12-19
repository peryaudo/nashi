// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_preferredTransition(_ r: Recorder) {
    let _: (UIViewController) -> UIViewController.Transition? = { $0.preferredTransition }
    let _: (UIViewController, UIViewController.Transition?) -> Void = { $0.preferredTransition = $1 }
    r.record("compiled", true)
}
