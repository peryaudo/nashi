// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_showDetailTargetDidChangeNotification(_ r: Recorder) {
    let _: () -> NSNotification.Name = { UIViewController.showDetailTargetDidChangeNotification }
    r.record("compiled", true)
}
