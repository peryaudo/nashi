// SPDX-License-Identifier: Apache-2.0

// The affine transform of Core Graphics (docs/spec/CoreGraphics/CGAffineTransform.md).
import NashiRuntime

@frozen
public struct CGAffineTransform: Sendable, BitwiseCopyable {
    public var a: CGFloat
    public var b: CGFloat
    public var c: CGFloat
    public var d: CGFloat
    public var tx: CGFloat
    public var ty: CGFloat

    public init() {
        nashiUnimplemented("CGAffineTransform.init()")
    }

    public init(a: CGFloat, b: CGFloat, c: CGFloat, d: CGFloat, tx: CGFloat, ty: CGFloat) {
        nashiUnimplemented("CGAffineTransform.init(a:b:c:d:tx:ty:)")
    }

    public init(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat, _ tx: CGFloat, _ ty: CGFloat) {
        nashiUnimplemented("CGAffineTransform.init(_:_:_:_:_:_:)")
    }

    public init(rotationAngle angle: CGFloat) {
        nashiUnimplemented("CGAffineTransform.init(rotationAngle:)")
    }

    public init(scaleX sx: CGFloat, y sy: CGFloat) {
        nashiUnimplemented("CGAffineTransform.init(scaleX:y:)")
    }

    public init(translationX tx: CGFloat, y ty: CGFloat) {
        nashiUnimplemented("CGAffineTransform.init(translationX:y:)")
    }

    public init(_ components: CGAffineTransformComponents) {
        nashiUnimplemented("CGAffineTransform.init(_:)")
    }

    public static var identity: CGAffineTransform {
        nashiUnimplemented("CGAffineTransform.identity")
    }

    public var isIdentity: Bool {
        nashiUnimplemented("CGAffineTransform.isIdentity")
    }

    public func concatenating(_ t2: CGAffineTransform) -> CGAffineTransform {
        nashiUnimplemented("CGAffineTransform.concatenating(_:)")
    }

    public func inverted() -> CGAffineTransform {
        nashiUnimplemented("CGAffineTransform.inverted()")
    }

    public func rotated(by angle: CGFloat) -> CGAffineTransform {
        nashiUnimplemented("CGAffineTransform.rotated(by:)")
    }

    public func scaledBy(x sx: CGFloat, y sy: CGFloat) -> CGAffineTransform {
        nashiUnimplemented("CGAffineTransform.scaledBy(x:y:)")
    }

    public func translatedBy(x tx: CGFloat, y ty: CGFloat) -> CGAffineTransform {
        nashiUnimplemented("CGAffineTransform.translatedBy(x:y:)")
    }

    public func decomposed() -> CGAffineTransformComponents {
        nashiUnimplemented("CGAffineTransform.decomposed()")
    }
}

extension CGAffineTransform: Equatable {
    public static func == (lhs: CGAffineTransform, rhs: CGAffineTransform) -> Bool {
        nashiUnimplemented("CGAffineTransform.==(_:_:)")
    }
}

extension CGAffineTransform: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CGAffineTransform.hash(into:)")
    }
}

extension CGAffineTransform: Codable {
    public init(from decoder: any Decoder) throws {
        nashiUnimplemented("CGAffineTransform.init(from:)")
    }

    public func encode(to encoder: any Encoder) throws {
        nashiUnimplemented("CGAffineTransform.encode(to:)")
    }
}

@frozen
public struct CGAffineTransformComponents: Sendable, BitwiseCopyable {
    public var scale: CGSize
    public var horizontalShear: CGFloat
    public var rotation: CGFloat
    public var translation: CGVector

    public init() {
        nashiUnimplemented("CGAffineTransformComponents.init()")
    }

    public init(
        scale: CGSize = .init(width: 1, height: 1),
        horizontalShear: CGFloat = 0,
        rotation: CGFloat = 0,
        translation: CGVector = .zero
    ) {
        nashiUnimplemented("CGAffineTransformComponents.init(scale:horizontalShear:rotation:translation:)")
    }
}

extension CGPoint {
    public func applying(_ t: CGAffineTransform) -> CGPoint {
        nashiUnimplemented("CGPoint.applying(_:)")
    }
}

extension CGSize {
    public func applying(_ t: CGAffineTransform) -> CGSize {
        nashiUnimplemented("CGSize.applying(_:)")
    }
}

extension CGRect {
    public func applying(_ t: CGAffineTransform) -> CGRect {
        nashiUnimplemented("CGRect.applying(_:)")
    }
}
