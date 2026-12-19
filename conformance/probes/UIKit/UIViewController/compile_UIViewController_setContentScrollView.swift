// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_setContentScrollView(_ r: Recorder) {
    let _: (UIViewController, UIScrollView?) -> Void = { $0.setContentScrollView($1) }
    r.record("compiled", true)
}
