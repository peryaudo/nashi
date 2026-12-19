// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_popoverPresentationController(_ r: Recorder) {
    let _: (UIViewController) -> UIPopoverPresentationController? = { $0.popoverPresentationController }
    r.record("compiled", true)
}
