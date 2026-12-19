// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_isModalInPresentation(_ r: Recorder) {
    let _: (UIViewController) -> Bool = { $0.isModalInPresentation }
    let _: (UIViewController, Bool) -> Void = { $0.isModalInPresentation = $1 }
    r.record("compiled", true)
}
