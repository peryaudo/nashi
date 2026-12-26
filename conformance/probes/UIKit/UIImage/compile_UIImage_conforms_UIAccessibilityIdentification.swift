// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_conforms_UIAccessibilityIdentification(_ r: Recorder) {
    func require<T: UIAccessibilityIdentification>(_: T.Type) {}
    require(UIImage.self)
    let _: (any UIAccessibilityIdentification) -> String? = { $0.accessibilityIdentifier }
    let _: (any UIAccessibilityIdentification, String?) -> Void = { $0.accessibilityIdentifier = $1 }
    let _: (UIImage, String?) -> Void = { $0.accessibilityIdentifier = $1 }
    let _: (UIView, String?) -> Void = { $0.accessibilityIdentifier = $1 }
    r.record("compiles", true)
}
