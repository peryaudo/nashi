// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_nibBundle(_ r: Recorder) {
    let _: (UIViewController) -> Bundle? = { $0.nibBundle }
    r.record("compiled", true)
}
