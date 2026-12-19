// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_type_UIWindow(_ r: Recorder) {
    let _: UIView.Type = UIWindow.self
    r.record("compiled", true)
}
