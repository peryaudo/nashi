// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_performSegue_withIdentifier_sender(_ r: Recorder) {
    let _: (UIViewController, String, Any?) -> Void = { $0.performSegue(withIdentifier: $1, sender: $2) }
    r.record("compiled", true)
}
