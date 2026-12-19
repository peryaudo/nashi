// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_unwind_for_towards(_ r: Recorder) {
    let _: (UIViewController, UIStoryboardSegue, UIViewController) -> Void = { $0.unwind(for: $1, towards: $2) }
    r.record("compiled", true)
}
