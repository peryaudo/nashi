// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_leadingAnchor(_ r: Recorder) {
    let _: (UIView) -> NSLayoutXAxisAnchor = { $0.leadingAnchor }
    r.record("compiled", true)
}
