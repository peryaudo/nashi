// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_isViewLoaded(_ r: Recorder) {
    let _: (UIViewController) -> Bool = { $0.isViewLoaded }
    r.record("compiled", true)
}
