// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_showDetailViewController_sender(_ r: Recorder) {
    let _: (UIViewController, UIViewController, Any?) -> Void = { $0.showDetailViewController($1, sender: $2) }
    r.record("compiled", true)
}
