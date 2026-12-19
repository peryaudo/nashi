// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_separateSecondaryViewController_for(_ r: Recorder) {
    let _: (UIViewController, UISplitViewController) -> UIViewController? = { $0.separateSecondaryViewController(for: $1) }
    r.record("compiled", true)
}
