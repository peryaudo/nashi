// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_prepare_for_sender(_ r: Recorder) {
    let _: (UIViewController, UIStoryboardSegue, Any?) -> Void = { $0.prepare(for: $1, sender: $2) }
    r.record("compiled", true)
}
