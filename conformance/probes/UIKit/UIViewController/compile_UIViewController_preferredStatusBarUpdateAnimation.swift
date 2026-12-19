// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_preferredStatusBarUpdateAnimation(_ r: Recorder) {
    let _: (UIViewController) -> UIStatusBarAnimation = { $0.preferredStatusBarUpdateAnimation }
    r.record("compiled", true)
}
