// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_preferredStatusBarStyle(_ r: Recorder) {
    let _: (UIViewController) -> UIStatusBarStyle = { $0.preferredStatusBarStyle }
    r.record("compiled", true)
}
