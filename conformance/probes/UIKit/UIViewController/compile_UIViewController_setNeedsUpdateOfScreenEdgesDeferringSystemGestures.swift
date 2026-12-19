// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_setNeedsUpdateOfScreenEdgesDeferringSystemGestures(_ r: Recorder) {
    let _: (UIViewController) -> Void = { $0.setNeedsUpdateOfScreenEdgesDeferringSystemGestures() }
    r.record("compiled", true)
}
