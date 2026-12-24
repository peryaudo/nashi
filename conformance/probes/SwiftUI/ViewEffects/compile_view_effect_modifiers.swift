// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Box: Shape {
    func path(in rect: CGRect) -> Path { Path(rect) }
}

@MainActor
func probe_SwiftUI_ViewEffects_compile_view_effect_modifiers(_ r: Recorder) {
    let clips = { (view: Text) in
        _ = view.clipped()
        _ = view.clipped(antialiased: true)
        _ = view.clipShape(Box())
        _ = view.clipShape(Box(), style: FillStyle(eoFill: true, antialiased: false))
    }
    let looks = { (view: Text, color: Color) in
        _ = view.shadow(radius: 2)
        _ = view.shadow(color: color, radius: 2, x: 1, y: 3)
        _ = view.brightness(0.5)
        _ = view.saturation(0.5)
    }
    let moves = { (view: Text, factor: CGFloat, size: CGSize, anchor: UnitPoint, angle: Angle, point: CGPoint) in
        _ = view.scaleEffect(factor)
        _ = view.scaleEffect(factor, anchor: anchor)
        _ = view.scaleEffect(size)
        _ = view.scaleEffect(size, anchor: anchor)
        _ = view.scaleEffect()
        _ = view.scaleEffect(x: factor)
        _ = view.scaleEffect(y: factor, anchor: anchor)
        _ = view.rotationEffect(angle)
        _ = view.rotationEffect(angle, anchor: anchor)
        _ = view.position(point)
        _ = view.position()
        _ = view.position(x: factor, y: factor)
    }
    let order = { (view: Text, kinds: ContentShapeKinds) in
        _ = view.zIndex(1.5)
        _ = view.allowsHitTesting(false)
        _ = view.contentShape(kinds, Box())
        _ = view.contentShape(kinds, Box(), eoFill: true)
    }
    _ = clips
    _ = looks
    _ = moves
    _ = order
    r.record("compiles", true)
}
