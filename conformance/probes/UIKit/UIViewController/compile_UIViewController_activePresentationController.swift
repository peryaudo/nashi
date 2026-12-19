// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_activePresentationController(_ r: Recorder) {
    let _: (UIViewController) -> UIPresentationController? = { $0.activePresentationController }
    r.record("compiled", true)
}
