// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_childForInterfaceOrientationLock(_ r: Recorder) {
    let _: (UIViewController) -> UIViewController? = { $0.childForInterfaceOrientationLock }
    r.record("compiled", true)
}
