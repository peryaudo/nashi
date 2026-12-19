// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_supportedInterfaceOrientations(_ r: Recorder) {
    let _: (UIViewController) -> UIInterfaceOrientationMask = { $0.supportedInterfaceOrientations }
    r.record("compiled", true)
}
