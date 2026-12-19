// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_present_animated_completion(_ r: Recorder) {
    let _: (UIViewController, UIViewController, Bool, (() -> Void)?) -> Void = { $0.present($1, animated: $2, completion: $3) }
    r.record("compiled", true)
}
