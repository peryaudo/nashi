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
    override func layoutSubviews() { glyph.image = chevron() }

    // Nashi's own chevron. Template images are not rendered yet, so the tint is painted in.
    private func chevron() -> UIImage? {
        let scale = window?.screen.scale ?? UIScreen.main.scale
        let width = (glyph.bounds.width * scale).rounded(), height = (glyph.bounds.height * scale).rounded()
        guard let pixelWidth = Int(exactly: width), let pixelHeight = Int(exactly: height),
              let context = CGContext(data: nil, width: pixelWidth, height: pixelHeight, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        // A thin angle drawn locally, three points across, filling the recorded box.
        let line = 3 * scale
        context.setFillColor(tintColor.cgColor)
        context.move(to: CGPoint(x: 0, y: height / 2))
        context.addLine(to: CGPoint(x: width - line, y: 0))
        context.addLine(to: CGPoint(x: width, y: 0))
        context.addLine(to: CGPoint(x: line, y: height / 2))
        context.addLine(to: CGPoint(x: width, y: height))
        context.addLine(to: CGPoint(x: width - line, y: height))
        context.closePath()
        context.fillPath()
        return context.makeImage().map { UIImage(cgImage: $0, scale: scale, orientation: .up) }
    }
}

@MainActor
private final class NavigationBackDecoration: UIView {}
