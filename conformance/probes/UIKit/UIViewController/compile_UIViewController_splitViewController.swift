// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_splitViewController(_ r: Recorder) {
    let _: (UIViewController) -> UISplitViewController? = { $0.splitViewController }
    r.record("compiled", true)
}
