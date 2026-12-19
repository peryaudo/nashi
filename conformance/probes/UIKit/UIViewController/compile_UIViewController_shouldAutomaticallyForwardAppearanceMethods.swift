// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_shouldAutomaticallyForwardAppearanceMethods(_ r: Recorder) {
    let _: (UIViewController) -> Bool = { $0.shouldAutomaticallyForwardAppearanceMethods }
    r.record("compiled", true)
}
