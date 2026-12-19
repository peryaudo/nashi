// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_navigationItem(_ r: Recorder) {
    let _: (UIViewController) -> UINavigationItem = { $0.navigationItem }
    r.record("compiled", true)
}
