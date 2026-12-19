// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_ShowDetailTargetDidChangeMessage_viewController(_ r: Recorder) {
    let _: (UIViewController.ShowDetailTargetDidChangeMessage) -> UIViewController = { $0.viewController }
    r.record("compiled", true)
}
