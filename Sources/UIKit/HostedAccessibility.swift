// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics

// Nashi-owned Swift ABI entry point: the elements SwiftUI lists on a hosting view, in window
// coordinates (docs/spec/SwiftUI/AccessibilityModifiers.md, "Under an accessibility client").
@_silgen_name("_NashiSetHostedElements")
@usableFromInline
@MainActor
internal func nashiSetHostedElements(_ view: UIView, _ elements: [(String?, String?, UInt64, CGRect)]?) {
    let origin = view.window?.frame.origin ?? .zero
    view.hostedAccessibilityElements = elements?.map { element in
        ListedAccessibilityElement(label: element.0, value: element.1, traits: UIAccessibilityTraits(rawValue: element.2),
                                   frame: element.3.offsetBy(dx: origin.x, dy: origin.y))
    }
}
