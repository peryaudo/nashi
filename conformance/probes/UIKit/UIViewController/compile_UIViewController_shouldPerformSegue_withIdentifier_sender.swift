// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_shouldPerformSegue_withIdentifier_sender(_ r: Recorder) {
    let _: (UIViewController, String, Any?) -> Bool = { $0.shouldPerformSegue(withIdentifier: $1, sender: $2) }
    r.record("compiled", true)
}
