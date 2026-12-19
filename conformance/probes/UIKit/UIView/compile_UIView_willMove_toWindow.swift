// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_willMove_toWindow(_ r: Recorder) {
    let _: (UIView, UIWindow?) -> Void = { $0.willMove(toWindow: $1) }
    r.record("compiled", true)
}
