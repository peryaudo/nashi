// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_setNeedsUpdateOfPrefersInterfaceOrientationLocked(_ r: Recorder) {
    let _: (UIViewController) -> Void = { $0.setNeedsUpdateOfPrefersInterfaceOrientationLocked() }
    r.record("compiled", true)
}
