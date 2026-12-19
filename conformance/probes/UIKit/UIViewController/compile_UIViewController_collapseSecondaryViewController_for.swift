// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_collapseSecondaryViewController_for(_ r: Recorder) {
    let _: (UIViewController, UIViewController, UISplitViewController) -> Void = { $0.collapseSecondaryViewController($1, for: $2) }
    r.record("compiled", true)
}
