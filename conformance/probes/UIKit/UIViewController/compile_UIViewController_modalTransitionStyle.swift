// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_modalTransitionStyle(_ r: Recorder) {
    let _: (UIViewController) -> UIModalTransitionStyle = { $0.modalTransitionStyle }
    let _: (UIViewController, UIModalTransitionStyle) -> Void = { $0.modalTransitionStyle = $1 }
    r.record("compiled", true)
}
