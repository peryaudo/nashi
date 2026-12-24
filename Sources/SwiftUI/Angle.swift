// SPDX-License-Identifier: Apache-2.0

internal import NashiRuntime

@frozen public struct Angle: BitwiseCopyable, Comparable, Hashable, Sendable {
    public var radians: Double
    public var degrees: Double {
        get { nashiUnimplemented("Angle.degrees") }
        set { nashiUnimplemented("Angle.degrees") }
    }
    public init() { nashiUnimplemented("Angle.init()") }
    public init(radians: Double) { nashiUnimplemented("Angle.init(radians:)") }
    public init(degrees: Double) { nashiUnimplemented("Angle.init(degrees:)") }
    public static var zero: Angle { nashiUnimplemented("Angle.zero") }
    public static func degrees(_ degrees: Double) -> Angle { nashiUnimplemented("Angle.degrees(_:)") }
    public static func radians(_ radians: Double) -> Angle { nashiUnimplemented("Angle.radians(_:)") }
    public static func < (lhs: Angle, rhs: Angle) -> Bool { nashiUnimplemented("Angle.<") }
}
