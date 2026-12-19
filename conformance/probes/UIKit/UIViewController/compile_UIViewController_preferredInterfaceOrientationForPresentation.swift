// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_preferredInterfaceOrientationForPresentation(_ r: Recorder) {
    let _: (UIViewController) -> UIInterfaceOrientation = { $0.preferredInterfaceOrientationForPresentation }
    r.record("compiled", true)
}
