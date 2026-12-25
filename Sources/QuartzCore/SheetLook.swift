// SPDX-License-Identifier: Apache-2.0

// What a sheet's card draws beyond its layer values: docs/spec/SwiftUI/Covers.md, "Drawing of a sheet".

import Foundation
import CoreGraphics

package struct NashiSheetLook {
    package enum Grabber { case dark, light }
    package var castsShadow = false
    package var grabber: Grabber?

    package init() {}
}

extension CALayer {
    // The soft shadow of a floating sheet (memo, W1): a black Gaussian one of the card's rectangle,
    // 7 points down, deviation 16, opacity 0.088. A rectangle's is the product of one profile
    // along each side, which costs nothing even at a sheet's size.
    func renderSheetShadow(in ctx: CGContext) {
        guard nashiSheetLook.castsShadow, bounds.width > 0, bounds.height > 0,
              bounds.width <= 10_000, bounds.height <= 10_000 else { return }
        let offset: CGFloat = 7, scale = CGFloat(16) * CGFloat(2).squareRoot(), opacity: CGFloat = 0.088
        // Past this reach the shadow rounds to nothing; a sample every two points is stretched.
        let reach: CGFloat = 40, step: CGFloat = 2
        func profile(_ side: CGFloat) -> [CGFloat] {
            (0..<Int(((side + 2 * reach) / step).rounded(.up))).map { index in
                let at = -reach + (CGFloat(index) + 0.5) * step
                return CGFloat(erf(Double((side - at) / scale)) - erf(Double(-at / scale))) / 2
            }
        }
        let across = profile(bounds.width), down = profile(bounds.height)
        let field = down.flatMap { row in across.map { UInt8(($0 * row * opacity * 255).rounded()) } }
        nashiCompositeAlphaField(ctx, field, across.count, down.count,
                                 CGRect(x: bounds.minX - reach, y: bounds.minY + offset - reach,
                                        width: CGFloat(across.count) * step, height: CGFloat(down.count) * step))
    }

    // The pill at the top of a sheet, 36 by 5 points, that takes a share from what is under it.
    func renderSheetGrabber(in ctx: CGContext) {
        guard let grabber = nashiSheetLook.grabber else { return }
        let rect = CGRect(x: bounds.midX - 18, y: bounds.minY + 5, width: 36, height: 5)
        let strength: CGFloat = 56.5 / 255
        ctx.saveGState()
        ctx.setBlendMode(grabber == .dark ? .plusDarker : .plusLighter)
        let level: CGFloat = grabber == .dark ? 0 : 1
        ctx.setFillColor(CGColor(srgbRed: level, green: level, blue: level, alpha: strength))
        ctx.addPath(CGPath(roundedRect: rect, cornerWidth: 2.5, cornerHeight: 2.5, transform: nil))
        ctx.fillPath()
        ctx.restoreGState()
    }
}
