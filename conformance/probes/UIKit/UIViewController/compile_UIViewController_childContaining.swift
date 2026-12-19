// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_childContaining(_ r: Recorder) {
    let _: (UIViewController, UIStoryboardUnwindSegueSource) -> UIViewController? = { $0.childContaining($1) }
    r.record("compiled", true)
}
