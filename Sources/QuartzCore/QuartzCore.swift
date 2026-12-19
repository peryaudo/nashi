// SPDX-License-Identifier: Apache-2.0

// The transform matrix of Core Animation (docs/spec/QuartzCore/CATransform3D.md).
// https://developer.apple.com/documentation/quartzcore/catransform3d
@_exported import CoreGraphics
import NashiRuntime

public struct CATransform3D: Sendable, BitwiseCopyable {
    public var m11: CGFloat
    public var m12: CGFloat
    public var m13: CGFloat
    public var m14: CGFloat
    public var m21: CGFloat
    public var m22: CGFloat
    public var m23: CGFloat
    public var m24: CGFloat
    public var m31: CGFloat
    public var m32: CGFloat
    public var m33: CGFloat
    public var m34: CGFloat
    public var m41: CGFloat
    public var m42: CGFloat
    public var m43: CGFloat
    public var m44: CGFloat

    public init() {
        nashiUnimplemented("CATransform3D.init()")
    }

    public init(
        m11: CGFloat, m12: CGFloat, m13: CGFloat, m14: CGFloat,
        m21: CGFloat, m22: CGFloat, m23: CGFloat, m24: CGFloat,
        m31: CGFloat, m32: CGFloat, m33: CGFloat, m34: CGFloat,
        m41: CGFloat, m42: CGFloat, m43: CGFloat, m44: CGFloat
    ) {
        nashiUnimplemented("CATransform3D.init(m11:m12:m13:m14:m21:m22:m23:m24:m31:m32:m33:m34:m41:m42:m43:m44:)")
    }
}

public var CATransform3DIdentity: CATransform3D {
    nashiUnimplemented("CATransform3DIdentity")
}

public func CATransform3DMakeTranslation(_ tx: CGFloat, _ ty: CGFloat, _ tz: CGFloat) -> CATransform3D {
    nashiUnimplemented("CATransform3DMakeTranslation(_:_:_:)")
}

public func CATransform3DMakeScale(_ sx: CGFloat, _ sy: CGFloat, _ sz: CGFloat) -> CATransform3D {
    nashiUnimplemented("CATransform3DMakeScale(_:_:_:)")
}

public func CATransform3DMakeRotation(_ angle: CGFloat, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CATransform3D {
    nashiUnimplemented("CATransform3DMakeRotation(_:_:_:_:)")
}

public func CATransform3DTranslate(_ t: CATransform3D, _ tx: CGFloat, _ ty: CGFloat, _ tz: CGFloat) -> CATransform3D {
    nashiUnimplemented("CATransform3DTranslate(_:_:_:_:)")
}

public func CATransform3DScale(_ t: CATransform3D, _ sx: CGFloat, _ sy: CGFloat, _ sz: CGFloat) -> CATransform3D {
    nashiUnimplemented("CATransform3DScale(_:_:_:_:)")
}

public func CATransform3DRotate(_ t: CATransform3D, _ angle: CGFloat, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CATransform3D {
    nashiUnimplemented("CATransform3DRotate(_:_:_:_:_:)")
}

public func CATransform3DConcat(_ a: CATransform3D, _ b: CATransform3D) -> CATransform3D {
    nashiUnimplemented("CATransform3DConcat(_:_:)")
}

public func CATransform3DInvert(_ t: CATransform3D) -> CATransform3D {
    nashiUnimplemented("CATransform3DInvert(_:)")
}

public func CATransform3DIsIdentity(_ t: CATransform3D) -> Bool {
    nashiUnimplemented("CATransform3DIsIdentity(_:)")
}

public func CATransform3DEqualToTransform(_ a: CATransform3D, _ b: CATransform3D) -> Bool {
    nashiUnimplemented("CATransform3DEqualToTransform(_:_:)")
}

public func CATransform3DIsAffine(_ t: CATransform3D) -> Bool {
    nashiUnimplemented("CATransform3DIsAffine(_:)")
}

public func CATransform3DMakeAffineTransform(_ m: CGAffineTransform) -> CATransform3D {
    nashiUnimplemented("CATransform3DMakeAffineTransform(_:)")
}

public func CATransform3DGetAffineTransform(_ t: CATransform3D) -> CGAffineTransform {
    nashiUnimplemented("CATransform3DGetAffineTransform(_:)")
}
