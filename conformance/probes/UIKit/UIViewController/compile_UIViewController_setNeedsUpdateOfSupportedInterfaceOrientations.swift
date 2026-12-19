// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_setNeedsUpdateOfSupportedInterfaceOrientations(_ r: Recorder) {
    let _: (UIViewController) -> Void = { $0.setNeedsUpdateOfSupportedInterfaceOrientations() }
    r.record("compiled", true)
}
