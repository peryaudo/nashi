// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIFontMetrics.md.
internal import NashiRuntime

public struct UIContentSizeCategory: RawRepresentable, Hashable, Sendable {
    public init(rawValue: String) { nashiUnimplemented("UIContentSizeCategory.init(rawValue:)") }
    public let rawValue: String

    public static var unspecified: UIContentSizeCategory { nashiUnimplemented("UIContentSizeCategory.unspecified") }
    public static var extraSmall: UIContentSizeCategory { nashiUnimplemented("UIContentSizeCategory.extraSmall") }
    public static var small: UIContentSizeCategory { nashiUnimplemented("UIContentSizeCategory.small") }
    public static var medium: UIContentSizeCategory { nashiUnimplemented("UIContentSizeCategory.medium") }
    public static var large: UIContentSizeCategory { nashiUnimplemented("UIContentSizeCategory.large") }
    public static var extraLarge: UIContentSizeCategory { nashiUnimplemented("UIContentSizeCategory.extraLarge") }
    public static var extraExtraLarge: UIContentSizeCategory {
        nashiUnimplemented("UIContentSizeCategory.extraExtraLarge")
    }
    public static var extraExtraExtraLarge: UIContentSizeCategory {
        nashiUnimplemented("UIContentSizeCategory.extraExtraExtraLarge")
    }
    public static var accessibilityMedium: UIContentSizeCategory {
        nashiUnimplemented("UIContentSizeCategory.accessibilityMedium")
    }
    public static var accessibilityLarge: UIContentSizeCategory {
        nashiUnimplemented("UIContentSizeCategory.accessibilityLarge")
    }
    public static var accessibilityExtraLarge: UIContentSizeCategory {
        nashiUnimplemented("UIContentSizeCategory.accessibilityExtraLarge")
    }
    public static var accessibilityExtraExtraLarge: UIContentSizeCategory {
        nashiUnimplemented("UIContentSizeCategory.accessibilityExtraExtraLarge")
    }
    public static var accessibilityExtraExtraExtraLarge: UIContentSizeCategory {
        nashiUnimplemented("UIContentSizeCategory.accessibilityExtraExtraExtraLarge")
    }
}

extension UITraitCollection {
    public convenience init(preferredContentSizeCategory: UIContentSizeCategory) {
        nashiUnimplemented("UITraitCollection.init(preferredContentSizeCategory:)")
    }
    public var preferredContentSizeCategory: UIContentSizeCategory {
        nashiUnimplemented("UITraitCollection.preferredContentSizeCategory")
    }
}
