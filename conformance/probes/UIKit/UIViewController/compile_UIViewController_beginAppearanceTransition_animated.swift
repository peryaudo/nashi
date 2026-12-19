// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_beginAppearanceTransition_animated(_ r: Recorder) {
    let _: (UIViewController, Bool, Bool) -> Void = { $0.beginAppearanceTransition($1, animated: $2) }
    r.record("compiled", true)
}
