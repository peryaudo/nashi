// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIWindow_frame(_ r: Recorder) {
    let _: (UIWindow) -> CGRect = { $0.frame }
    let _: (UIWindow, CGRect) -> Void = { $0.frame = $1 }
    r.record("compiled", true)
}
