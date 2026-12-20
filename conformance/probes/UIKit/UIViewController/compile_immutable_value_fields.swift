// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

private struct ControllerValues {
    let insets: UIEdgeInsets
    let style: UIModalPresentationStyle
}

@MainActor
func probe_UIKit_UIViewController_compile_immutable_value_fields(_ r: Recorder) {
    let values = ControllerValues(insets: UIEdgeInsets(top: 2, left: 4, bottom: 6, right: 8),
                                  style: .fullScreen)
    let _: CGFloat = values.insets.bottom
    let _: Int = values.style.rawValue
    r.record("compiled", true)
}
