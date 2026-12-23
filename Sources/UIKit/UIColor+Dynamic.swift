// SPDX-License-Identifier: Apache-2.0

// The standard palette (docs/spec/UIKit/UIColor.md, U33–U35).

extension UIColor {
    // Elevated light colors are the base ones; elevated dark ones differ for backgrounds only
    // (docs/spec/UIKit/UITraitCollection.md, U10).
    private static func adaptable(_ light: UIColor, _ dark: UIColor, high: (UIColor, UIColor),
                                  elevatedDark: (UIColor, UIColor)? = nil) -> UIColor {
        UIColor(dynamicProvider: { traits in
            let isHigh = traits.accessibilityContrast == .high
            guard traits.userInterfaceStyle == .dark else { return isHigh ? high.0 : light }
            guard traits.userInterfaceLevel == .elevated, let elevatedDark else { return isHigh ? high.1 : dark }
            return isHigh ? elevatedDark.1 : elevatedDark.0
        })
    }

    private static func standardRGB(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat,
                                    alpha: CGFloat = 1) -> UIColor {
        UIColor(cgColor: CGColor(srgbRed: red / 255, green: green / 255, blue: blue / 255, alpha: alpha))
    }

    private static func extendedRGB(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat,
                                    alpha: CGFloat = 1) -> UIColor {
        UIColor(red: red / 255, green: green / 255, blue: blue / 255, alpha: alpha)
    }

    private static let adaptiveRed = adaptable(
        standardRGB(255, 56, 60), standardRGB(255, 66, 69),
        high: (standardRGB(233, 21, 45), standardRGB(255, 97, 101)))
    private static let adaptiveOrange = adaptable(
        standardRGB(255, 141, 40), standardRGB(255, 146, 48),
        high: (standardRGB(197, 83, 0), standardRGB(255, 160, 86)))
    private static let adaptiveYellow = adaptable(
        standardRGB(255, 204, 0), standardRGB(255, 214, 0),
        high: (standardRGB(161, 106, 0), standardRGB(254, 223, 67)))
    private static let adaptiveGreen = adaptable(
        standardRGB(52, 199, 89), standardRGB(48, 209, 88),
        high: (standardRGB(0, 137, 50), standardRGB(74, 217, 104)))
    private static let adaptiveMint = adaptable(
        standardRGB(0, 200, 179), standardRGB(0, 218, 195),
        high: (standardRGB(0, 133, 117), standardRGB(84, 223, 203)))
    private static let adaptiveTeal = adaptable(
        standardRGB(0, 195, 208), standardRGB(0, 210, 224),
        high: (standardRGB(0, 129, 152), standardRGB(59, 221, 236)))
    private static let adaptiveCyan = adaptable(
        standardRGB(0, 192, 232), standardRGB(60, 211, 254),
        high: (standardRGB(0, 126, 174), standardRGB(109, 217, 255)))
    private static let adaptiveBlue = adaptable(
        standardRGB(0, 136, 255), standardRGB(0, 145, 255),
        high: (standardRGB(30, 110, 244), standardRGB(92, 184, 255)))
    private static let adaptiveIndigo = adaptable(
        standardRGB(97, 85, 245), standardRGB(109, 124, 255),
        high: (standardRGB(86, 74, 222), standardRGB(167, 170, 255)))
    private static let adaptivePurple = adaptable(
        standardRGB(203, 48, 224), standardRGB(219, 52, 242),
        high: (standardRGB(176, 47, 194), standardRGB(234, 141, 255)))
    private static let adaptivePink = adaptable(
        standardRGB(255, 45, 85), standardRGB(255, 55, 95),
        high: (standardRGB(231, 18, 77), standardRGB(255, 138, 196)))
    private static let adaptiveBrown = adaptable(
        standardRGB(172, 127, 94), standardRGB(183, 138, 102),
        high: (standardRGB(149, 109, 81), standardRGB(219, 166, 121)))
    private static let adaptiveGray = adaptable(
        standardRGB(142, 142, 147), standardRGB(142, 142, 147),
        high: (standardRGB(108, 108, 112), standardRGB(174, 174, 178)))
    private static let adaptiveGray2 = adaptable(
        extendedRGB(174, 174, 178), extendedRGB(99, 99, 102),
        high: (extendedRGB(142, 142, 147), extendedRGB(124, 124, 128)))
    private static let adaptiveGray3 = adaptable(
        extendedRGB(199, 199, 204), extendedRGB(72, 72, 74),
        high: (extendedRGB(174, 174, 178), extendedRGB(84, 84, 86)))
    private static let adaptiveGray4 = adaptable(
        extendedRGB(209, 209, 214), extendedRGB(58, 58, 60),
        high: (extendedRGB(188, 188, 192), extendedRGB(68, 68, 70)))
    private static let adaptiveGray5 = adaptable(
        extendedRGB(229, 229, 234), extendedRGB(44, 44, 46),
        high: (extendedRGB(216, 216, 220), extendedRGB(54, 54, 56)))
    private static let adaptiveGray6 = adaptable(
        extendedRGB(242, 242, 247), extendedRGB(28, 28, 30),
        high: (extendedRGB(235, 235, 240), extendedRGB(36, 36, 38)))

    public class var systemRed: UIColor { adaptiveRed }
    public class var systemOrange: UIColor { adaptiveOrange }
    public class var systemYellow: UIColor { adaptiveYellow }
    public class var systemGreen: UIColor { adaptiveGreen }
    public class var systemMint: UIColor { adaptiveMint }
    public class var systemTeal: UIColor { adaptiveTeal }
    public class var systemCyan: UIColor { adaptiveCyan }
    public class var systemBlue: UIColor { adaptiveBlue }
    public class var systemIndigo: UIColor { adaptiveIndigo }
    public class var systemPurple: UIColor { adaptivePurple }
    public class var systemPink: UIColor { adaptivePink }
    public class var systemBrown: UIColor { adaptiveBrown }
    public class var systemGray: UIColor { adaptiveGray }
    public class var systemGray2: UIColor { adaptiveGray2 }
    public class var systemGray3: UIColor { adaptiveGray3 }
    public class var systemGray4: UIColor { adaptiveGray4 }
    public class var systemGray5: UIColor { adaptiveGray5 }
    public class var systemGray6: UIColor { adaptiveGray6 }

    private static let black0 = UIColor(cgColor: CGColor(genericGrayGamma2_2Gray: 0, alpha: 1))
    private static let white1 = UIColor(cgColor: CGColor(genericGrayGamma2_2Gray: 1, alpha: 1))
    private static let adaptiveLabel = adaptable(black0, white1, high: (black0, white1))
    private static let adaptiveSecondaryLabel = adaptable(
        standardRGB(60, 60, 67, alpha: 0.6), standardRGB(235, 235, 245, alpha: 0.6),
        high: (standardRGB(60, 60, 67, alpha: 0.8),
               standardRGB(235, 235, 245, alpha: 178 / 255)))
    private static let adaptiveTertiaryLabel = adaptable(
        standardRGB(60, 60, 67, alpha: 76 / 255), standardRGB(235, 235, 245, alpha: 76 / 255),
        high: (standardRGB(60, 60, 67, alpha: 178 / 255),
               standardRGB(235, 235, 245, alpha: 140 / 255)))
    private static let adaptiveQuaternaryLabel = adaptable(
        standardRGB(60, 60, 67, alpha: 45 / 255), standardRGB(235, 235, 245, alpha: 40 / 255),
        high: (standardRGB(60, 60, 67, alpha: 140 / 255),
               standardRGB(235, 235, 245, alpha: 102 / 255)))
    private static let adaptivePlaceholder = adaptable(
        standardRGB(60, 60, 67, alpha: 76 / 255), standardRGB(235, 235, 245, alpha: 76 / 255),
        high: (standardRGB(60, 60, 67, alpha: 178 / 255),
               standardRGB(235, 235, 245, alpha: 140 / 255)))
    private static let separatorLight = extendedRGB(60, 60, 67, alpha: 0.12)
    private static let separatorDark = extendedRGB(84, 84, 88, alpha: 0.5)
    private static let adaptiveSeparator = adaptable(
        separatorLight, separatorDark, high: (separatorLight, separatorDark))
    private static let opaqueLight = extendedRGB(198, 198, 200)
    private static let opaqueDark = extendedRGB(56, 56, 58)
    private static let adaptiveOpaqueSeparator = adaptable(opaqueLight, opaqueDark, high: (opaqueLight, opaqueDark))
    private static let linkLight = extendedRGB(0, 122, 255)
    private static let linkDark = extendedRGB(9, 132, 255)
    private static let adaptiveLink = adaptable(linkLight, linkDark, high: (linkLight, linkDark))
    private static let adaptiveTint = adaptable(
        standardRGB(0, 136, 255), standardRGB(0, 145, 255),
        high: (standardRGB(30, 110, 244), standardRGB(92, 184, 255)))

    public class var label: UIColor { adaptiveLabel }
    public class var secondaryLabel: UIColor { adaptiveSecondaryLabel }
    public class var tertiaryLabel: UIColor { adaptiveTertiaryLabel }
    public class var quaternaryLabel: UIColor { adaptiveQuaternaryLabel }
    public class var placeholderText: UIColor { adaptivePlaceholder }
    public class var separator: UIColor { adaptiveSeparator }
    public class var opaqueSeparator: UIColor { adaptiveOpaqueSeparator }
    public class var link: UIColor { adaptiveLink }
    public class var tintColor: UIColor { adaptiveTint }

    private static let adaptiveFill = adaptable(
        extendedRGB(120, 120, 128, alpha: 0.2), extendedRGB(120, 120, 128, alpha: 0.36),
        high: (extendedRGB(120, 120, 128, alpha: 0.28), extendedRGB(120, 120, 128, alpha: 0.44)))
    private static let adaptiveSecondaryFill = adaptable(
        extendedRGB(120, 120, 128, alpha: 0.16), extendedRGB(120, 120, 128, alpha: 0.32),
        high: (extendedRGB(120, 120, 128, alpha: 0.24), extendedRGB(120, 120, 128, alpha: 0.4)))
    private static let adaptiveTertiaryFill = adaptable(
        extendedRGB(118, 118, 128, alpha: 0.12), extendedRGB(118, 118, 128, alpha: 0.24),
        high: (extendedRGB(118, 118, 128, alpha: 0.2), extendedRGB(118, 118, 128, alpha: 0.32)))
    private static let adaptiveQuaternaryFill = adaptable(
        extendedRGB(116, 116, 128, alpha: 0.08), extendedRGB(118, 118, 128, alpha: 0.18),
        high: (extendedRGB(116, 116, 128, alpha: 0.16), extendedRGB(118, 118, 128, alpha: 0.26)))

    public class var systemFill: UIColor { adaptiveFill }
    public class var secondarySystemFill: UIColor { adaptiveSecondaryFill }
    public class var tertiarySystemFill: UIColor { adaptiveTertiaryFill }
    public class var quaternarySystemFill: UIColor { adaptiveQuaternaryFill }

    private static let adaptiveBackground = adaptable(
        white, black, high: (white, black),
        elevatedDark: (extendedRGB(28, 28, 30), extendedRGB(36, 36, 38)))
    private static let adaptiveSecondaryBackground = adaptable(
        extendedRGB(242, 242, 247), extendedRGB(28, 28, 30), high: (extendedRGB(235, 235, 240), extendedRGB(36, 36, 38)),
        elevatedDark: (extendedRGB(44, 44, 46), extendedRGB(54, 54, 56)))
    private static let adaptiveTertiaryBackground = adaptable(
        white, extendedRGB(44, 44, 46), high: (white, extendedRGB(54, 54, 56)),
        elevatedDark: (extendedRGB(58, 58, 60), extendedRGB(68, 68, 70)))
    private static let adaptiveGroupedBackground = adaptable(
        extendedRGB(242, 242, 247), black, high: (extendedRGB(235, 235, 240), black),
        elevatedDark: (extendedRGB(28, 28, 30), extendedRGB(36, 36, 38)))
    private static let adaptiveSecondaryGroupedBackground = adaptable(
        white, extendedRGB(28, 28, 30), high: (white, extendedRGB(36, 36, 38)),
        elevatedDark: (extendedRGB(44, 44, 46), extendedRGB(54, 54, 56)))
    private static let adaptiveTertiaryGroupedBackground = adaptable(
        extendedRGB(242, 242, 247), extendedRGB(44, 44, 46), high: (extendedRGB(235, 235, 240), extendedRGB(54, 54, 56)),
        elevatedDark: (extendedRGB(58, 58, 60), extendedRGB(68, 68, 70)))
    private static let adaptiveTableBackground = adaptable(
        extendedRGB(242, 242, 247), black, high: (extendedRGB(235, 235, 240), black),
        elevatedDark: (extendedRGB(28, 28, 30), extendedRGB(36, 36, 38)))

    public class var systemBackground: UIColor { adaptiveBackground }
    public class var secondarySystemBackground: UIColor { adaptiveSecondaryBackground }
    public class var tertiarySystemBackground: UIColor { adaptiveTertiaryBackground }
    public class var systemGroupedBackground: UIColor { adaptiveGroupedBackground }
    public class var secondarySystemGroupedBackground: UIColor { adaptiveSecondaryGroupedBackground }
    public class var tertiarySystemGroupedBackground: UIColor { adaptiveTertiaryGroupedBackground }
    public class var groupTableViewBackground: UIColor { adaptiveTableBackground }
}
