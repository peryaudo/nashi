// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_view(_ r: Recorder) {
    let _: (UIViewController) -> UIView? = { $0.view }
    let _: (UIViewController, UIView?) -> Void = { $0.view = $1 }
    r.record("compiled", true)
}
