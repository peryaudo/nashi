// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_prefersHomeIndicatorAutoHidden(_ r: Recorder) {
    let _: (UIViewController) -> Bool = { $0.prefersHomeIndicatorAutoHidden }
    r.record("compiled", true)
}
