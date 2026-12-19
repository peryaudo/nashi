// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_viewRespectsSystemMinimumLayoutMargins(_ r: Recorder) {
    let _: (UIViewController) -> Bool = { $0.viewRespectsSystemMinimumLayoutMargins }
    let _: (UIViewController, Bool) -> Void = { $0.viewRespectsSystemMinimumLayoutMargins = $1 }
    r.record("compiled", true)
}
