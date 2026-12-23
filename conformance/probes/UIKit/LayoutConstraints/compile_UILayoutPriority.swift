// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_compile_UILayoutPriority(_ r: Recorder) {
    let named: [UILayoutPriority] = [
        .required, .defaultHigh, .dragThatCanResizeScene, .sceneSizeStayPut,
        .dragThatCannotResizeScene, .defaultLow, .fittingSizeLevel
    ]
    _ = { (value: Float) -> [UILayoutPriority] in [UILayoutPriority(value), UILayoutPriority(rawValue: value)] }
    let _: [Float] = named.map { $0.rawValue }
    r.record("compiled", true)
}
