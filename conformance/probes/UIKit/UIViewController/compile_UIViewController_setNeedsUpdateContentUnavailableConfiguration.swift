// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_setNeedsUpdateContentUnavailableConfiguration(_ r: Recorder) {
    let _: (UIViewController) -> Void = { $0.setNeedsUpdateContentUnavailableConfiguration() }
    r.record("compiled", true)
}
