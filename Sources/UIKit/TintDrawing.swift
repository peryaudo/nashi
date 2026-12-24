// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
import QuartzCore
internal import NashiRuntime
internal import NashiFontBackend

// What a tint and the drawing of controls need of UIKit's views (docs/spec/SwiftUI/Tint.md).

extension UIView {
    /// Whether this view or one around it was given a tint.
    internal var hasSetTint: Bool { ownTint != nil || superview?.hasSetTint == true }
}

extension NavigationBackIndicator {
    /// Under a tint the recorded dark mark is a neutral gray (SwiftUI/SystemFont/pushed_screen_tinted).
    internal var recordedDarkMarkColor: UIColor {
        let edge: CGFloat = hasSetTint ? 243 : 244
        return UIColor(red: edge / 255, green: 243.0 / 255, blue: edge / 255, alpha: 1)
    }
}

// The track, selected segment and titles, in a layer so that no view is added. The colors are those of
// SwiftUI/SystemFont/dark_picker_progress_points and segmented_picker_tinted.
@_silgen_name("_NashiDrawSegments")
@usableFromInline
@MainActor
internal func nashiDrawSegments(_ control: UISegmentedControl, dark: Bool) {
    let size = CGSize(width: control.bounds.width, height: control.segmentFrames.map(\.maxY).max() ?? 0)
    let scale = UIScreen.main.scale
    guard size.width > 0, size.height > 0, size.width.isFinite, size.height.isFinite,
          size.width * scale <= 16_384, size.height * scale <= 16_384 else { return }
    guard let context = CGContext(data: nil, width: Int((size.width * scale).rounded(.up)),
                                  height: Int((size.height * scale).rounded(.up)), bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    else { nashiUnimplemented("UISegmentedControl drawing") }
    context.scaleBy(x: scale, y: scale)
    let traits = UITraitCollection(userInterfaceStyle: dark ? .dark : .light)
    func fill(_ color: UIColor, capsule rect: CGRect) {
        guard rect.width > 0, rect.height > 0 else { return }
        context.setFillColor(color.resolvedColor(with: traits).cgColor)
        let radius = min(rect.width, rect.height) / 2
        context.addPath(CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil))
        context.fillPath()
    }
    fill(.tertiarySystemFill, capsule: CGRect(origin: .zero, size: size))
    for (index, segment) in zip(control.segmentTitles, control.segmentFrames).enumerated() {
        let (title, frame) = segment
        let selected = index == control.selectedSegmentIndex
        if selected {
            fill(dark ? UIColor(red: 90.0 / 255, green: 90.0 / 255, blue: 95.0 / 255, alpha: 1) : .white, capsule: frame.insetBy(dx: 2, dy: 2))
        }
        let font = UIFont.systemFont(ofSize: 13, weight: selected ? .semibold : .regular)
        let width = (font.runs(title) ?? [(font.face, title)]).reduce(0) {
            $0 + $1.face.drawnAdvance($1.text) * font.pointSize / CGFloat($1.face.units)
        }
        context.saveGState()
        context.clip(to: frame)
        context.setFillColor(UIColor.label.resolvedColor(with: traits).cgColor)
        context.translateBy(x: max(frame.minX, frame.midX - width / 2),
                            y: size.height - frame.midY - (font.ascender + font.descender) / 2)
        if !title.isEmpty { nashiFillText(title, font: font, in: context, member: "UISegmentedControl drawing") }
        context.restoreGState()
    }
    let layer = CALayer()
    layer.frame = CGRect(origin: .zero, size: size)
    layer.contentsScale = scale
    layer.contents = context.makeImage()
    control.layer.addSublayer(layer)
}
