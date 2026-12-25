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

// Places the card at `height` above the bottom safe area, floating or filling the sheet's place,
// and answers its scale and the bottom safe area of its content.
@_silgen_name("_NashiPlaceSheet")
@usableFromInline
@MainActor
internal func nashiPlaceSheet(_ controller: UIViewController, _ height: CGFloat, _ floating: Bool,
                              _ indicator: Bool) -> (scale: CGFloat, bottom: CGFloat) {
    guard let card = nashiSheetCard(controller) as? WindowPresentationView,
          let window = card.window else { return (1, 0) }
    card.layer.setAffineTransform(.identity)
    let screen = window.bounds
    var scale: CGFloat = 1, bottom: CGFloat = 0
    if floating {
        // A sheet lower than the bottom safe area floats further in and leaves that area out.
        let safe = window.safeAreaInsets.bottom
        let low = height < safe
        let inset: CGFloat = low ? 28 : 8
        bottom = low ? 0 : safe
        scale = (screen.width - 2 * inset) / screen.width
        card.bounds = CGRect(x: 0, y: 0, width: screen.width, height: height + bottom)
        card.center = CGPoint(x: screen.midX, y: screen.maxY - inset - card.bounds.height * scale / 2)
        card.cutSheetCorners(floatingBottomRadius: (62 - inset) / scale)
    } else {
        card.frame = InterfaceGeometry.sheetFrame(in: window)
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
