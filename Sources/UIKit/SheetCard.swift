// SPDX-License-Identifier: Apache-2.0

// Where the card of a hosted sheet rests: docs/spec/SwiftUI/Covers.md, "Drawing of a sheet".

import CoreGraphics
import Foundation
import QuartzCore
internal import NashiRuntime

@_silgen_name("_NashiSheetCard")
@usableFromInline
@MainActor
internal func nashiSheetCard(_ controller: UIViewController) -> UIView? {
    var view = controller.viewIfLoaded?.superview
    while let next = view, !(next is WindowPresentationView) { view = next.superview }
    return view
}

// Where a sheet of a height rests (SwiftUI/Covers memo, T1): its distance from the sides and the
// bottom, and whether it is taller than the detent by the bottom safe area. The recordings give
// these at the heights named; between them nothing is known.
private func rest(_ height: CGFloat, maximum: CGFloat) -> (inset: CGFloat, addsSafeArea: Bool) {
    if height >= maximum || height >= 770 { return (0, true) }
    if height <= 60 { return (28, false) }
    if height == 100 { return (8, false) }
    if height >= 150 && height <= 750 { return (8, true) }
    nashiUnimplemented("PresentationDetent.height(_:) between the recorded heights")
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
    let (inset, addsSafeArea) = rest(height, maximum: maximum)
    let floating = inset > 0
    // A sheet that can rest far in leaves the bottom safe area out of its content.
    let bottom = rest(lowest, maximum: maximum).inset == 28 ? 0 : safe.bottom
    var scale: CGFloat = 1
    if floating {
        scale = (screen.width - 2 * inset) / screen.width
        card.bounds = CGRect(x: 0, y: 0, width: screen.width, height: height + (addsSafeArea ? safe.bottom : 0))
        card.center = CGPoint(x: screen.midX, y: screen.maxY - inset - card.bounds.height * scale / 2)
        card.cutSheetCorners(floatingBottomRadius: (62 - inset) / scale)
    } else {
        var frame = InterfaceGeometry.sheetFrame(in: window)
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
