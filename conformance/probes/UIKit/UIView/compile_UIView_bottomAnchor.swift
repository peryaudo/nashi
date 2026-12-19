// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_bottomAnchor(_ r: Recorder) {
    let _: (UIView) -> NSLayoutYAxisAnchor = { $0.bottomAnchor }
    r.record("compiled", true)
}
