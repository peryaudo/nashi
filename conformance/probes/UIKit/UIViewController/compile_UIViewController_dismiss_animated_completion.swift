// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_dismiss_animated_completion(_ r: Recorder) {
    let _: (UIViewController, Bool, (() -> Void)?) -> Void = { $0.dismiss(animated: $1, completion: $2) }
    r.record("compiled", true)
}
