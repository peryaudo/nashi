// SPDX-License-Identifier: Apache-2.0

import Foundation

/// What a view's accessibility properties read before the app writes them, while a session serves it.
/// The rule: docs/spec/UIKit/AccessibilityBasics.md, "Under an accessibility client".
internal struct AccessibilityDefaults {
    var isElement = false
    var label: String?
    var value: String?
    var traits: UIAccessibilityTraits = .none
}

internal struct ListedAccessibilityElement {
    var label: String?
    var value: String?
    var traits: UIAccessibilityTraits
    var frame: CGRect
}
