// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_restorationIdentifier(_ r: Recorder) {
    let _: (UIViewController) -> String? = { $0.restorationIdentifier }
    let _: (UIViewController, String?) -> Void = { $0.restorationIdentifier = $1 }
    r.record("compiled", true)
}
