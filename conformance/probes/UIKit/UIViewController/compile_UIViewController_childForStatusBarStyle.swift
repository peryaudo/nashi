// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_childForStatusBarStyle(_ r: Recorder) {
    let _: (UIViewController) -> UIViewController? = { $0.childForStatusBarStyle }
    r.record("compiled", true)
}
