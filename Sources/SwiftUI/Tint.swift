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

    /// The color of a text: in the label of an enabled button the tint, unless a style names another.
    internal func textColor(own: ForegroundPaint?) -> UIColor {
        if isButtonLabel, isEnabled, own == nil, foregroundPaint == nil, let tintColor { return tintColor }
        return foregroundColor(own: own)
    }

    /// Outside a list a tinted link's label is painted as a button's is.
    internal mutating func takeLinkTint(inList: Bool) {
        if tint != nil && !inList { isButtonLabel = true }
    }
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
