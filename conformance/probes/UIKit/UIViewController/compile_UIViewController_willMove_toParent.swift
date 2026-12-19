// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_willMove_toParent(_ r: Recorder) {
    let _: (UIViewController, UIViewController?) -> Void = { $0.willMove(toParent: $1) }
    r.record("compiled", true)
}
