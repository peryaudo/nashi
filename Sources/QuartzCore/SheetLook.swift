// SPDX-License-Identifier: Apache-2.0

// What a sheet's card draws beyond its layer values: docs/spec/SwiftUI/Covers.md, "Drawing of a sheet".

import Foundation
import CoreGraphics

package struct NashiSheetLook {
    package enum Grabber { case dark, light }
    package var castsShadow = false
    package var grabber: Grabber?
    package var bottomCut: ((CGRect) -> (outline: CGPath, corners: [CGRect]))?

    package init() {}
}

extension CALayer {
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
