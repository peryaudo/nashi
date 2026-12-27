// SPDX-License-Identifier: Apache-2.0

// A frame of the animation clock that only fades what the last pass drew changes those layers and
// lays nothing out: docs/spec/nashi/AnimationFrameCost.md.
import Foundation
import CoreGraphics
import QuartzCore
import UIKit

/// The layers drawn under an opacity on its way, with what each had before it was multiplied in.
@MainActor internal struct FadingPart {
    let value: AnimatedValue
    let target: Double
    /// The opacity the pass multiplied in.
    let alpha: Float
    let layers: [(layer: CALayer, base: Float)]
    /// The opacities around this one, the nearest first.
    var outer: [Float] = []

    private func opacity(_ base: Float, under alpha: Float) -> Float {
        outer.reduce(base * alpha, *)
    }

    /// Whether the layers still show what this part drew: nothing else has taken or changed them.
    var isHeld: Bool {
        layers.allSatisfy { $0.layer.superlayer != nil && $0.layer.opacity == opacity($0.base, under: alpha) }
    }

    func show(_ alpha: Float) {
        for (layer, base) in layers { layer.opacity = opacity(base, under: alpha) }
    }

    static func alpha(_ opacity: Double) -> Float { Float(opacity.isNaN ? 0 : min(1, max(0, opacity))) }
}

/// A framework-owned solid color can update its background without laying out its view.
@MainActor internal struct SolidColorPart {
    let layer: CALayer
    let value: AnimatedValue
    let model: [Double]
    let original: UIColor
    let initial: CGColor

    func isHeld(by host: CALayer) -> Bool {
        guard layer.contents == nil else { return false }
        var parent = layer.superlayer
        while let ancestor = parent {
            if ancestor === host { return true }
            parent = ancestor.superlayer
        }
        return false
    }

    static func color(_ shown: [Double], model: [Double], original: UIColor) -> UIColor {
        guard shown != model else { return original }
        let rgb = Oklab.color(shown)
        return UIColor(red: CGFloat(rgb[0]), green: CGFloat(rgb[1]), blue: CGFloat(rgb[2]),
                       alpha: CGFloat(min(1, max(0, shown[3]))))
    }

    func show(at frame: Int) {
        let shown = value.shown(model, animation: nil, frame: frame)
        let drawable = shown.allSatisfy(\.isFinite) ? shown : model
        layer.backgroundColor = Self.color(drawable, model: model, original: original).cgColor
    }
}

extension ViewEngine {
    func drawSolidColorFrame() -> Bool {
        guard !framesNeedPasses, !changePending, !isDrawingPass, let host, !host.nashiViewNeedsLayout,
              !solidColorParts.isEmpty, animation.isMovingOnly(solidColorParts.map(\.value)),
              solidColorParts.allSatisfy({ $0.isHeld(by: host.layer) }),
              Set(solidColorParts.map { ObjectIdentifier($0.value) }).count == solidColorParts.count else { return false }
        animation.beginFrame()
        for part in solidColorParts where part.value.isRunning {
            part.show(at: AnimationClock.frame)
            if part.value.isRunning { animation.stillMoving(part.value, costPart: .passColor) }
        }
        return true
    }

    /// Draws the clock's frame by changing the opacities alone. False, with nothing done, where the frame
    /// has more to change than that or something waits for a pass.
    func drawFadingFrame() -> Bool {
        guard !framesNeedPasses, !changePending, !isDrawingPass, let host, !host.nashiViewNeedsLayout,
              !fadingParts.isEmpty, animation.isMovingOnly(fadingParts.map(\.value)) else { return false }
        animation.beginFrame()
        // Chosen before any is shown: the views under one opacity share its value, which the first of
        // them to be shown past its end stops.
        for part in fadingParts.filter({ $0.value.isRunning }) {
            let shown = part.value.shown([part.target], animation: nil, frame: AnimationClock.frame)[0]
            part.show(FadingPart.alpha(shown.isFinite ? shown : part.target))
            if part.value.isRunning { animation.stillMoving(part.value, costPart: .passOpacity) }
        }
        return true
    }
}
