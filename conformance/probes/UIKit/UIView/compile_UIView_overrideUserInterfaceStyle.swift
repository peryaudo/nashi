// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_overrideUserInterfaceStyle(_ r: Recorder) {
    let _: (UIView) -> UIUserInterfaceStyle = { $0.overrideUserInterfaceStyle }
    let _: (UIView, UIUserInterfaceStyle) -> Void = { $0.overrideUserInterfaceStyle = $1 }
    r.record("compiled", true)
}
