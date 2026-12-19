// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_preferredScreenEdgesDeferringSystemGestures(_ r: Recorder) {
    let _: (UIViewController) -> UIRectEdge = { $0.preferredScreenEdgesDeferringSystemGestures }
    r.record("compiled", true)
}
