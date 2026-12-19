// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_additionalSafeAreaInsets(_ r: Recorder) {
    let _: (UIViewController) -> UIEdgeInsets = { $0.additionalSafeAreaInsets }
    let _: (UIViewController, UIEdgeInsets) -> Void = { $0.additionalSafeAreaInsets = $1 }
    r.record("compiled", true)
}
