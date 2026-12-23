// SPDX-License-Identifier: Apache-2.0

// The timing function a transaction holds: docs/spec/QuartzCore/CATransaction.md.
import Foundation
internal import NashiRuntime

public struct CAMediaTimingFunctionName: RawRepresentable, Hashable, Sendable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }

    public static var linear: CAMediaTimingFunctionName { .init(rawValue: "linear") }
    public static var easeIn: CAMediaTimingFunctionName { .init(rawValue: "easeIn") }
    public static var easeOut: CAMediaTimingFunctionName { .init(rawValue: "easeOut") }
    public static var easeInEaseOut: CAMediaTimingFunctionName { .init(rawValue: "easeInEaseOut") }
    public static var `default`: CAMediaTimingFunctionName { .init(rawValue: "default") }
}

// One instance stands for each name, so the initializer for a name replaces itself.
private protocol SharedByName {}
extension SharedByName {
    init(shared instance: AnyObject) { self = instance as! Self }
}

open class CAMediaTimingFunction: NSObject, NSSecureCoding, SharedByName {
    private let points: [Float]

    nonisolated(unsafe) private static let namedInstances: [CAMediaTimingFunctionName: CAMediaTimingFunction] = [
        .linear: CAMediaTimingFunction(controlPoints: 0, 0, 1, 1),
        .easeIn: CAMediaTimingFunction(controlPoints: 0.42, 0, 1, 1),
        .easeOut: CAMediaTimingFunction(controlPoints: 0, 0, 0.58, 1),
        .easeInEaseOut: CAMediaTimingFunction(controlPoints: 0.42, 0, 0.58, 1),
        .default: CAMediaTimingFunction(controlPoints: 0.25, 0.1, 0.25, 1),
    ]

    public convenience init(name: CAMediaTimingFunctionName) {
        guard let instance = Self.namedInstances[name] else {
            preconditionFailure("CAMediaTimingFunctionInvalid: unknown timing function name")
        }
        self.init(shared: instance)
    }
    public init(controlPoints c1x: Float, _ c1y: Float, _ c2x: Float, _ c2y: Float) {
        points = [0, 0, c1x, c1y, c2x, c2y, 1, 1]
        super.init()
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("CAMediaTimingFunction.init(coder:)") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("CAMediaTimingFunction.encode(with:)") }
    // https://developer.apple.com/documentation/foundation/nssecurecoding/supportssecurecoding
    open class var supportsSecureCoding: Bool { true }

    open override func isEqual(_ object: Any?) -> Bool {
        (object as? CAMediaTimingFunction)?.points == points
    }
    open override var hash: Int { points.hashValue }

    // A message, so that a value of another class under the timing key does not answer it.
    @objc open dynamic func getControlPoint(at idx: Int, values ptr: UnsafeMutablePointer<Float>) {
        precondition((0...3).contains(idx), "The control point index must be from 0 to 3")
        ptr[0] = points[2 * idx]
        ptr[1] = points[2 * idx + 1]
    }
}
