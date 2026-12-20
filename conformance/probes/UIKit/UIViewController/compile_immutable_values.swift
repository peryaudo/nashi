// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_immutable_values(_ r: Recorder) {
    func copy<T: BitwiseCopyable>(_ value: T) -> T { value }
    let insets = copy(UIEdgeInsets(top: 3, left: 5, bottom: 7, right: 11))
    let style = copy(UIModalPresentationStyle.overFullScreen)
    let _: CGFloat = insets.top
    let _: Int = style.rawValue
    r.record("compiled", true)
}
