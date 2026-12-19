// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_allowedChildrenForUnwinding_from(_ r: Recorder) {
    let _: (UIViewController, UIStoryboardUnwindSegueSource) -> [UIViewController] = { $0.allowedChildrenForUnwinding(from: $1) }
    r.record("compiled", true)
}
