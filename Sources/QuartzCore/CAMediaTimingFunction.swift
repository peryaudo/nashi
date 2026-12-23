// SPDX-License-Identifier: Apache-2.0

// The timing function a transaction holds: docs/spec/QuartzCore/CATransaction.md.
import Foundation
internal import NashiRuntime

public struct CAMediaTimingFunctionName: RawRepresentable, Hashable, Sendable {
    public var rawValue: String { nashiUnimplemented("CAMediaTimingFunctionName.rawValue") }
    public init(rawValue: String) { nashiUnimplemented("CAMediaTimingFunctionName.init(rawValue:)") }

    public static var linear: CAMediaTimingFunctionName { nashiUnimplemented("CAMediaTimingFunctionName.linear") }
    public static var easeIn: CAMediaTimingFunctionName { nashiUnimplemented("CAMediaTimingFunctionName.easeIn") }
    public static var easeOut: CAMediaTimingFunctionName { nashiUnimplemented("CAMediaTimingFunctionName.easeOut") }
    public static var easeInEaseOut: CAMediaTimingFunctionName {
        nashiUnimplemented("CAMediaTimingFunctionName.easeInEaseOut")
    }
    public static var `default`: CAMediaTimingFunctionName {
        nashiUnimplemented("CAMediaTimingFunctionName.default")
    }
}

open class CAMediaTimingFunction: NSObject, NSSecureCoding {
    public convenience init(name: CAMediaTimingFunctionName) {
        nashiUnimplemented("CAMediaTimingFunction.init(name:)")
    }
    public init(controlPoints c1x: Float, _ c1y: Float, _ c2x: Float, _ c2y: Float) {
        nashiUnimplemented("CAMediaTimingFunction.init(controlPoints:_:_:_:)")
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("CAMediaTimingFunction.init(coder:)") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("CAMediaTimingFunction.encode(with:)") }
    open class var supportsSecureCoding: Bool { nashiUnimplemented("CAMediaTimingFunction.supportsSecureCoding") }

    open func getControlPoint(at idx: Int, values ptr: UnsafeMutablePointer<Float>) {
        nashiUnimplemented("CAMediaTimingFunction.getControlPoint(at:values:)")
    }
}
