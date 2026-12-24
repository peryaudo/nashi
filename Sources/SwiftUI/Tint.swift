// SPDX-License-Identifier: Apache-2.0

import Foundation
import UIKit
import CoreGraphics
import QuartzCore

// What `View.tint(_:)` colors: docs/spec/SwiftUI/Tint.md.

extension EnvironmentValues {
    /// The tint of the environment as it looks in its color scheme, nil where none is set.
    /// `Color.red` is the system's red, as it is for a foreground style.
    internal var tintColor: UIColor? {
        tint.map { resolved($0.color ?? .systemRed) }
    }

    /// The color of a text. In a button's label a text that no style paints takes the tint or the
    /// accent, and a disabled one a gray that depends on the button's place.
    internal func textColor(own: ForegroundPaint?, inList: Bool) -> UIColor {
        guard isButtonLabel, own == nil, foregroundPaint == nil else { return foregroundColor(own: own) }
        if self[BarItemKey.self] {
            // Over the bar the light gray is recorded as it looks, not as an opacity.
            guard isEnabled else {
                return colorScheme == .dark ? disabledTitle(opacity: 78.0 / 255)
                    : UIColor(red: 177.0 / 255, green: 177.0 / 255, blue: 177.0 / 255, alpha: 1)
            }
            return tintColor ?? foregroundColor()
        }
        guard isEnabled else { return inList ? disabledTitle(opacity: 0.25) : resolved(.tertiaryLabel) }
        return tintColor ?? resolved(.systemBlue)
    }

    /// Black in the light style, as the oracle's grays over white are; white in the dark one.
    private func disabledTitle(opacity: CGFloat) -> UIColor {
        let level: CGFloat = colorScheme == .dark ? 1 : 0
        return UIColor(red: level, green: level, blue: level, alpha: opacity)
    }

    /// Outside a list a link's label is painted as a button's is.
    internal mutating func takeLinkStyle(inList: Bool) {
        if !inList { isButtonLabel = true }
    }

    /// A color at a further level of its hierarchy, 1 for the secondary one.
    internal func faded(_ color: UIColor, level: Int) -> UIColor {
        let opacity: [CGFloat] = [0.5, 0.25, 0.18, 0.18]
        return color.withAlphaComponent(color.cgColor.alpha * opacity[level - 1])
    }

    /// The default color of the fifth level.
    internal var quinaryLabel: UIColor {
        colorScheme == .dark ? UIColor(red: 235.0 / 255, green: 235.0 / 255, blue: 245.0 / 255, alpha: 20.0 / 255)
            : UIColor(red: 60.0 / 255, green: 60.0 / 255, blue: 67.0 / 255, alpha: 22.0 / 255)
    }

    /// The strongest spoke of a tinted spinner is a little fainter than the tint.
    internal var spinnerTint: UIColor? {
        tintColor.map { $0.withAlphaComponent($0.cgColor.alpha * (colorScheme == .dark ? 0.78 : 0.855)) }
    }
}

/// Whether the view is in an item of a navigation bar.
internal enum BarItemKey: EnvironmentKey {
    static let defaultValue = false
}

/// Gives a hosted control the tint, which its subviews inherit.
@MainActor internal func applyTint(_ environment: EnvironmentValues, to view: UIView) {
    if let color = environment.tintColor { view.tintColor = color }
}

/// The track of a tinted switch that was turned on after it first showed, which its views leave unpainted.
@MainActor internal func drawTintedTrack(_ environment: EnvironmentValues, in track: UIView) {
    guard let color = environment.tintColor else { return }
    let fill = CALayer()
    fill.frame = track.bounds
    fill.cornerRadius = track.bounds.height / 2
    fill.backgroundColor = color.cgColor
    track.layer.addSublayer(fill)
}
