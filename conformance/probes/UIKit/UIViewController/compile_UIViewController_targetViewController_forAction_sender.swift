// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_targetViewController_forAction_sender(_ r: Recorder) {
    let _: (UIViewController, Selector, Any?) -> UIViewController? = { $0.targetViewController(forAction: $1, sender: $2) }
    r.record("compiled", true)
}
