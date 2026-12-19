// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_preferredContentSize(_ r: Recorder) {
    let _: (UIViewController) -> CGSize = { $0.preferredContentSize }
    let _: (UIViewController, CGSize) -> Void = { $0.preferredContentSize = $1 }
    r.record("compiled", true)
}
