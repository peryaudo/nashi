// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_canPerformUnwindSegueAction_from_sender(_ r: Recorder) {
    let _: (UIViewController, Selector, UIViewController, Any?) -> Bool = { $0.canPerformUnwindSegueAction($1, from: $2, sender: $3) }
    r.record("compiled", true)
}
