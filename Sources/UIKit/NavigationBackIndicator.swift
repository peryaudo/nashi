// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
internal import NashiRuntime

/// The public views the oracle records below a back button without a text
/// (UINavigationController.md, N36). The views around them are private there.
@MainActor
internal final class NavigationBackIndicator: UIView {
    private let hidden = NavigationBackDecoration(frame: CGRect(x: 0, y: 0, width: 44, height: 44))
    private let visible = NavigationBackDecoration(frame: CGRect(x: 0, y: CGFloat(32) / 3, width: 44, height: 23))
    private let glyph = UIImageView(frame: CGRect(x: CGFloat(41) / 3, y: 0, width: CGFloat(49) / 3, height: 23))

    /// Whether the bar is a SwiftUI stack's, whose dark mark is recorded.
    var hasRecordedDarkColor = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        hidden.isHidden = true
        let unseen = UIImageView(frame: CGRect(x: 0, y: CGFloat(25) / 3, width: CGFloat(59) / 3, height: 28))
        unseen.tintColor = .white
        hidden.addSubview(unseen)
        let edge = UIView(frame: CGRect(x: 44, y: 0, width: 0, height: 44))
        edge.backgroundColor = .white
        hidden.addSubview(edge)
        visible.addSubview(glyph)
        addSubview(hidden)
        addSubview(visible)
    }
    required init?(coder: NSCoder) { nashiUnimplemented("NavigationBackIndicator.init(coder:)") }

    // A tint inherited anew after a removal need not send tintColorDidChange.
    override func tintColorDidChange() { setNeedsLayout() }
    override func didMoveToSuperview() { setNeedsLayout() }
    override func didMoveToWindow() { setNeedsLayout() }
    override func userInterfaceStyleDidChange() {
        super.userInterfaceStyleDidChange()
        setNeedsLayout()
    }
    override func layoutSubviews() { glyph.image = mark() }

    // The set's chevron where the symbol of the image view's size is drawn (PROMPT.md §2.2 item 10). In the light style it
    // has the darkest color of SwiftUI/SystemFont/return_mark_dark_standing, under a tint too
    // (return_mark_ink_tinted). A SwiftUI stack's mark has the recorded color of dark_back_button_points
    // in the dark style; UIKit's bar, which is not observed there, keeps the tint.
    private func mark() -> UIImage? {
        let color: CGColor
        if effectiveUserInterfaceStyle != .dark {
            color = UIColor(red: 25.0 / 255, green: 25.0 / 255, blue: 29.0 / 255, alpha: 1).cgColor
        } else if hasRecordedDarkColor {
            color = recordedDarkMarkColor.cgColor
        } else {
            color = tintColor.resolvedColor(with: styleTraits).cgColor
        }
        // The image view's box is that of the symbol at 17 points, semibold and large.
        return SystemIcon.mark(named: "chevron.backward", pointSize: 17, weight: .semibold, scale: .large,
                               size: glyph.bounds.size, color: color,
                               screenScale: window?.screen.scale ?? UIScreen.main.scale)
    }
}

@MainActor
private final class NavigationBackDecoration: UIView {}
