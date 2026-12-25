// SPDX-License-Identifier: Apache-2.0

// Where the card of a hosted sheet rests: docs/spec/SwiftUI/Covers.md, "Drawing of a sheet".

import CoreGraphics
import Foundation
import QuartzCore

@_silgen_name("_NashiSheetCard")
@usableFromInline
@MainActor
internal func nashiSheetCard(_ controller: UIViewController) -> UIView? {
    var view = controller.viewIfLoaded?.superview
    while let next = view, !(next is WindowPresentationView) { view = next.superview }
    return view
}

// How a sheet whose detent is `height` above the bottom safe area rests (SwiftUI/Covers memo, T1):
// its distance from the sides and the bottom, the share of the bottom safe area its content gets,
// and whether the card is taller than the detent by that area. A low sheet floats far in and leaves
// the area out; from 76 to 100 points both go over, evenly, to those of a tall one; one within
// 10 points of the large sheet fills the width.
private func rest(_ height: CGFloat, maximum: CGFloat) -> (inset: CGFloat, share: CGFloat, addsSafeArea: Bool) {
    if height >= maximum - 10 { return (0, 1, true) }
    let near = min(max((height - 76) / 24, 0), 1)
    return (28 - 20 * near, near, height > 100)
}

extension WindowPresentationView {
    // A floating sheet shows its bottom corners in every drawing, and both ends are one cut,
    // which costs one pass over the card.
    func cutFloatingSheetCorners(bottomRadius: CGFloat) {
        let top = Self.smoothCut(radius: 38, atBottom: false)
        let bottom = Self.smoothCut(radius: bottomRadius, atBottom: true)
        layer.nashiScreenCornerCut = nil
        layer.nashiCornerCut = { bounds in
            let above = top(bounds), below = bottom(bounds)
            // On a short card the two ends of a side meet and are one box.
            let corners = zip(above.corners, below.corners).flatMap { $0.intersects($1) ? [$0.union($1)] : [$0, $1] }
            return (above.outline.intersection(below.outline), corners)
        }
    }
}

// Places the card of a sheet that rests at `height` above the bottom safe area, floating or
// filling the width, and answers its scale and the bottom safe area of its content. The lowest
// detent of the sheet, at `lowest`, decides that area at every height.
@_silgen_name("_NashiPlaceSheet")
@usableFromInline
@MainActor
internal func nashiPlaceSheet(_ controller: UIViewController, _ height: CGFloat, _ lowest: CGFloat,
                              _ indicator: Bool) -> (scale: CGFloat, bottom: CGFloat) {
    guard let card = nashiSheetCard(controller) as? WindowPresentationView,
          let window = card.window else { return (1, 0) }
    card.layer.setAffineTransform(.identity)
    let screen = window.bounds
    let safe = window.safeAreaInsets
    let maximum = screen.height - safe.top - safe.bottom
    let (inset, _, addsSafeArea) = rest(height, maximum: maximum)
    let floating = inset > 0
    // Whole pixels of the screen, downward.
    let pixels = window.screen.scale
    let bottom = (safe.bottom * rest(lowest, maximum: maximum).share * pixels + 0.001).rounded(.down) / pixels
    var scale: CGFloat = 1
    if floating {
        scale = (screen.width - 2 * inset) / screen.width
        card.bounds = CGRect(x: 0, y: 0, width: screen.width, height: height + (addsSafeArea ? safe.bottom : 0))
        card.center = CGPoint(x: screen.midX, y: screen.maxY - inset - card.bounds.height * scale / 2)
        card.cutFloatingSheetCorners(bottomRadius: (62 - inset) / scale)
    } else {
        let wrapper = card.superview as? WindowPresentationView ?? card
        var frame = InterfaceGeometry.sheetFrame(in: window, lowered: wrapper.isLowered)
        if height < maximum {
            frame = CGRect(x: 0, y: screen.maxY - height - safe.bottom, width: screen.width, height: height + safe.bottom)
        }
        card.frame = frame
        card.cutSheetCorners()
    }
    card.layer.nashiSheetLook.castsShadow = floating
    card.layer.nashiSheetLook.grabber = indicator
        ? card.effectiveUserInterfaceStyle == .dark ? .light : .dark : nil
    // The views between the card and the controller's view fill the card.
    var container: UIView = card
    while let inner = container.subviews.first {
        inner.frame = container.bounds
        if inner === controller.viewIfLoaded { break }
        container = inner
    }
    card.superview?.setNeedsLayout()
    return (scale, bottom)
}
