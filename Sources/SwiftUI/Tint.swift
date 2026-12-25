// SPDX-License-Identifier: Apache-2.0

import Foundation
import UIKit
import CoreGraphics
import QuartzCore
internal import NashiRuntime

// What `View.tint(_:)` colors: docs/spec/SwiftUI/Tint.md.

extension EnvironmentValues {
    /// The tint of the environment as it looks in its color scheme, nil where none is set.
    internal var tintColor: UIColor? {
        tint.map { resolved($0.uiColor) }
    }

    internal func tinted(or color: UIColor) -> UIColor { tintColor ?? color }

    /// The default color of a level, 0 for the first.
    internal func levelColor(_ level: Int, label: UIColor) -> UIColor {
        // The fifth level's color is SwiftUI/Tint/levels_default_foreground.
        let quinary = colorScheme == .dark ? UIColor(red: 235.0 / 255, green: 235.0 / 255, blue: 245.0 / 255, alpha: 20.0 / 255)
            : UIColor(red: 60.0 / 255, green: 60.0 / 255, blue: 67.0 / 255, alpha: 22.0 / 255)
        let levels: [UIColor] = [label, .secondaryLabel, .tertiaryLabel, .quaternaryLabel, quinary]
        guard level < levels.count else { nashiUnimplemented("ShapeStyle.quinary") }
        return resolved(levels[level])
    }

    /// A disabled title in a navigation bar. Over the bar the light gray is recorded as it looks,
    /// not as an opacity.
    internal var disabledBarTitle: UIColor {
        colorScheme == .dark ? UIColor(white: 1, alpha: 78.0 / 255)
            : UIColor(red: 177.0 / 255, green: 177.0 / 255, blue: 177.0 / 255, alpha: 1)
    }

    /// A color at a further level of its hierarchy, 1 for the secondary one.
    internal func faded(_ color: UIColor, level: Int) -> UIColor {
        let opacity: [CGFloat] = [0.5, 0.25, 0.18, 0.18]
        return color.withAlphaComponent(color.cgColor.alpha * opacity[level - 1])
    }

    /// The strongest spoke of a tinted spinner is a little fainter than the tint.
    internal func spinnerColor(untinted: UIColor) -> UIColor {
        tintColor.map { $0.withAlphaComponent($0.cgColor.alpha * (colorScheme == .dark ? 0.78 : 0.855)) } ?? untinted
    }
}

/// For a view that a tint reaches and the target cannot yet draw in it.
@MainActor internal func requireNoTint(_ environment: EnvironmentValues) {
    guard environment.tint == nil else { nashiUnimplemented("View.tint(_:)") }
}

/// Whether the view is in an item of a navigation bar.
internal enum BarItemKey: EnvironmentKey {
    static let defaultValue = false
}

extension ShapeStyle where Self == HierarchicalShapeStyle {
    public static var tertiary: HierarchicalShapeStyle { HierarchicalShapeStyle(level: 2) }
    public static var quaternary: HierarchicalShapeStyle { HierarchicalShapeStyle(level: 3) }
    public static var quinary: HierarchicalShapeStyle { HierarchicalShapeStyle(level: 4) }
}

extension ForegroundPaint {
    /// This color, or a color a level was taken of, at a level of its hierarchy.
    internal func atLevel(_ level: Int) -> ForegroundPaint {
        var color = self
        if case let .faded(base, _) = self { color = base }
        return level == 0 ? color : .faded(color, level: level)
    }
}

extension Text {
    /// A style already set wins; only a level of it still takes this one's color.
    internal nonisolated func composingForeground(_ style: some ShapeStyle) -> Text {
        var result = self
        if let foreground {
            guard case .level = foreground else { return self }
            result.foreground = foreground.over(ForegroundPaint(style))
        } else {
            result.foreground = ForegroundPaint(style)
        }
        return result
    }
}

/// Gives a view the tint, which its subviews inherit.
@MainActor internal func applyTint(_ color: UIColor?, to view: UIView) {
    if let color { view.tintColor = color }
}

/// The track of a tinted switch that was turned on after it first showed, which its views leave unpainted.
@MainActor internal func drawTintedTrack(_ environment: EnvironmentValues, in track: UIView, turnedOn: Bool) {
    guard turnedOn, let color = environment.tintColor else { return }
    let fill = CALayer()
    fill.frame = track.bounds
    fill.cornerRadius = track.bounds.height / 2
    fill.backgroundColor = color.cgColor
    track.layer.addSublayer(fill)
}
