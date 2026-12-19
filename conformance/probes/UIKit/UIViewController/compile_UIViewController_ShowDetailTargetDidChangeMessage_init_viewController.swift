// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_ShowDetailTargetDidChangeMessage_init_viewController(_ r: Recorder) {
    let _: (UIViewController) -> UIViewController.ShowDetailTargetDidChangeMessage = { UIViewController.ShowDetailTargetDidChangeMessage(viewController: $0) }
    r.record("compiled", true)
}
