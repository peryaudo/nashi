// SPDX-License-Identifier: Apache-2.0

// The members of UIColor whose value depends on a trait collection. They trap until the area of
// dynamic and system colors (docs/spec/UIKit/UIColor.md, "Scope").

internal import NashiRuntime

/// Named by the signatures below; its members belong to the area of trait collections.
@objc(UITraitCollection)
open class UITraitCollection: NSObject, @unchecked Sendable {
    private init(unavailable: Void) { nashiUnimplemented("UITraitCollection.init") }
}

extension UIColor {
    public func resolvedColor(with traitCollection: UITraitCollection) -> UIColor {
        nashiUnimplemented("UIColor.resolvedColor(with:)")
    }

    public class var systemBlue: UIColor { nashiUnimplemented("UIColor.systemBlue") }
    public class var systemBrown: UIColor { nashiUnimplemented("UIColor.systemBrown") }
    public class var systemCyan: UIColor { nashiUnimplemented("UIColor.systemCyan") }
    public class var systemGreen: UIColor { nashiUnimplemented("UIColor.systemGreen") }
    public class var systemIndigo: UIColor { nashiUnimplemented("UIColor.systemIndigo") }
    public class var systemMint: UIColor { nashiUnimplemented("UIColor.systemMint") }
    public class var systemOrange: UIColor { nashiUnimplemented("UIColor.systemOrange") }
    public class var systemPink: UIColor { nashiUnimplemented("UIColor.systemPink") }
    public class var systemPurple: UIColor { nashiUnimplemented("UIColor.systemPurple") }
    public class var systemRed: UIColor { nashiUnimplemented("UIColor.systemRed") }
    public class var systemTeal: UIColor { nashiUnimplemented("UIColor.systemTeal") }
    public class var systemYellow: UIColor { nashiUnimplemented("UIColor.systemYellow") }
    public class var systemGray: UIColor { nashiUnimplemented("UIColor.systemGray") }
    public class var systemGray2: UIColor { nashiUnimplemented("UIColor.systemGray2") }
    public class var systemGray3: UIColor { nashiUnimplemented("UIColor.systemGray3") }
    public class var systemGray4: UIColor { nashiUnimplemented("UIColor.systemGray4") }
    public class var systemGray5: UIColor { nashiUnimplemented("UIColor.systemGray5") }
    public class var systemGray6: UIColor { nashiUnimplemented("UIColor.systemGray6") }
    public class var label: UIColor { nashiUnimplemented("UIColor.label") }
    public class var secondaryLabel: UIColor { nashiUnimplemented("UIColor.secondaryLabel") }
    public class var tertiaryLabel: UIColor { nashiUnimplemented("UIColor.tertiaryLabel") }
    public class var quaternaryLabel: UIColor { nashiUnimplemented("UIColor.quaternaryLabel") }
    public class var systemFill: UIColor { nashiUnimplemented("UIColor.systemFill") }
    public class var secondarySystemFill: UIColor { nashiUnimplemented("UIColor.secondarySystemFill") }
    public class var tertiarySystemFill: UIColor { nashiUnimplemented("UIColor.tertiarySystemFill") }
    public class var quaternarySystemFill: UIColor { nashiUnimplemented("UIColor.quaternarySystemFill") }
    public class var placeholderText: UIColor { nashiUnimplemented("UIColor.placeholderText") }
    public class var tintColor: UIColor { nashiUnimplemented("UIColor.tintColor") }
    public class var systemBackground: UIColor { nashiUnimplemented("UIColor.systemBackground") }
    public class var secondarySystemBackground: UIColor { nashiUnimplemented("UIColor.secondarySystemBackground") }
    public class var tertiarySystemBackground: UIColor { nashiUnimplemented("UIColor.tertiarySystemBackground") }
    public class var systemGroupedBackground: UIColor { nashiUnimplemented("UIColor.systemGroupedBackground") }
    public class var secondarySystemGroupedBackground: UIColor { nashiUnimplemented("UIColor.secondarySystemGroupedBackground") }
    public class var tertiarySystemGroupedBackground: UIColor { nashiUnimplemented("UIColor.tertiarySystemGroupedBackground") }
    public class var separator: UIColor { nashiUnimplemented("UIColor.separator") }
    public class var opaqueSeparator: UIColor { nashiUnimplemented("UIColor.opaqueSeparator") }
    public class var link: UIColor { nashiUnimplemented("UIColor.link") }
    public class var groupTableViewBackground: UIColor { nashiUnimplemented("UIColor.groupTableViewBackground") }
}
