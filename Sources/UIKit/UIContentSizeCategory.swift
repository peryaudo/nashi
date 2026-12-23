// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIFontMetrics.md.
internal import NashiRuntime

public struct UIContentSizeCategory: RawRepresentable, Hashable, Sendable {
    public init(rawValue: String) { self.rawValue = rawValue }
    public let rawValue: String

    public static var unspecified: UIContentSizeCategory { .init(rawValue: "_UICTContentSizeCategoryUnspecified") }
    public static var extraSmall: UIContentSizeCategory { .init(rawValue: "UICTContentSizeCategoryXS") }
    public static var small: UIContentSizeCategory { .init(rawValue: "UICTContentSizeCategoryS") }
    public static var medium: UIContentSizeCategory { .init(rawValue: "UICTContentSizeCategoryM") }
    public static var large: UIContentSizeCategory { .init(rawValue: "UICTContentSizeCategoryL") }
    public static var extraLarge: UIContentSizeCategory { .init(rawValue: "UICTContentSizeCategoryXL") }
    public static var extraExtraLarge: UIContentSizeCategory { .init(rawValue: "UICTContentSizeCategoryXXL") }
    public static var extraExtraExtraLarge: UIContentSizeCategory { .init(rawValue: "UICTContentSizeCategoryXXXL") }
    public static var accessibilityMedium: UIContentSizeCategory {
        .init(rawValue: "UICTContentSizeCategoryAccessibilityM")
    }
    public static var accessibilityLarge: UIContentSizeCategory {
        .init(rawValue: "UICTContentSizeCategoryAccessibilityL")
    }
    public static var accessibilityExtraLarge: UIContentSizeCategory {
        .init(rawValue: "UICTContentSizeCategoryAccessibilityXL")
    }
    public static var accessibilityExtraExtraLarge: UIContentSizeCategory {
        .init(rawValue: "UICTContentSizeCategoryAccessibilityXXL")
    }
    public static var accessibilityExtraExtraExtraLarge: UIContentSizeCategory {
        .init(rawValue: "UICTContentSizeCategoryAccessibilityXXXL")
    }

    /// The sized categories, smallest first.
    internal static let sized: [UIContentSizeCategory] = [
        .extraSmall, .small, .medium, .large, .extraLarge, .extraExtraLarge, .extraExtraExtraLarge,
        .accessibilityMedium, .accessibilityLarge, .accessibilityExtraLarge, .accessibilityExtraExtraLarge,
        .accessibilityExtraExtraExtraLarge,
    ]
}

extension UITraitCollection {
    public convenience init(preferredContentSizeCategory: UIContentSizeCategory) {
        let known = UIContentSizeCategory.sized.contains(preferredContentSizeCategory)
        self.init(userInterfaceStyle: .unspecified,
                  contentSizeCategory: known ? preferredContentSizeCategory : .unspecified)
    }
    public var preferredContentSizeCategory: UIContentSizeCategory { contentSizeCategory }
}
