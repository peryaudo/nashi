// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_edgesForExtendedLayout(_ r: Recorder) {
    let _: (UIViewController) -> UIRectEdge = { $0.edgesForExtendedLayout }
    let _: (UIViewController, UIRectEdge) -> Void = { $0.edgesForExtendedLayout = $1 }
    r.record("compiled", true)
}
