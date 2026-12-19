// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_overrideUserInterfaceStyle(_ r: Recorder) {
    let _: (UIViewController) -> UIUserInterfaceStyle = { $0.overrideUserInterfaceStyle }
    let _: (UIViewController, UIUserInterfaceStyle) -> Void = { $0.overrideUserInterfaceStyle = $1 }
    r.record("compiled", true)
}
