// SPDX-License-Identifier: Apache-2.0

// The geometry types of Core Graphics (docs/spec/CoreGraphics/Geometry.md).
import NashiRuntime

public struct CGPoint: Sendable, BitwiseCopyable {
    public var x: CGFloat
    public var y: CGFloat

    public init() {
        nashiUnimplemented("CGPoint.init()")
    }

    public init(x: CGFloat, y: CGFloat) {
        nashiUnimplemented("CGPoint.init(x:y:)")
    }

    public init(x: Double, y: Double) {
        nashiUnimplemented("CGPoint.init(x:y:)")
    }

    public init(x: Int, y: Int) {
        nashiUnimplemented("CGPoint.init(x:y:)")
    }

    public static var zero: CGPoint {
        nashiUnimplemented("CGPoint.zero")
    }

    public func equalTo(_ point2: CGPoint) -> Bool {
        nashiUnimplemented("CGPoint.equalTo(_:)")
    }

    @available(iOS 18.0, *)
    public var formattedDescription: String {
        nashiUnimplemented("CGPoint.formattedDescription")
    }
}

extension CGPoint: Equatable {
    public static func == (lhs: CGPoint, rhs: CGPoint) -> Bool {
        nashiUnimplemented("CGPoint.==(_:_:)")
    }
}

extension CGPoint: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CGPoint.hash(into:)")
    }
}

extension CGPoint: CustomDebugStringConvertible {
    public var debugDescription: String {
        nashiUnimplemented("CGPoint.debugDescription")
    }
}

extension CGPoint: CustomReflectable {
    public var customMirror: Mirror {
        nashiUnimplemented("CGPoint.customMirror")
    }
}

extension CGPoint: Codable {
    public init(from decoder: any Decoder) throws {
        nashiUnimplemented("CGPoint.init(from:)")
    }

    public func encode(to encoder: any Encoder) throws {
        nashiUnimplemented("CGPoint.encode(to:)")
    }
}

public struct CGSize: Sendable, BitwiseCopyable {
    public var width: CGFloat
    public var height: CGFloat

    public init() {
        nashiUnimplemented("CGSize.init()")
    }

    public init(width: CGFloat, height: CGFloat) {
        nashiUnimplemented("CGSize.init(width:height:)")
    }

    public init(width: Double, height: Double) {
        nashiUnimplemented("CGSize.init(width:height:)")
    }

    public init(width: Int, height: Int) {
        nashiUnimplemented("CGSize.init(width:height:)")
    }

    public static var zero: CGSize {
        nashiUnimplemented("CGSize.zero")
    }

    public func equalTo(_ size2: CGSize) -> Bool {
        nashiUnimplemented("CGSize.equalTo(_:)")
    }

    @available(iOS 18.0, *)
    public var formattedDescription: String {
        nashiUnimplemented("CGSize.formattedDescription")
    }
}

extension CGSize: Equatable {
    public static func == (lhs: CGSize, rhs: CGSize) -> Bool {
        nashiUnimplemented("CGSize.==(_:_:)")
    }
}

extension CGSize: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CGSize.hash(into:)")
    }
}

extension CGSize: CustomDebugStringConvertible {
    public var debugDescription: String {
        nashiUnimplemented("CGSize.debugDescription")
    }
}

extension CGSize: CustomReflectable {
    public var customMirror: Mirror {
        nashiUnimplemented("CGSize.customMirror")
    }
}

extension CGSize: Codable {
    public init(from decoder: any Decoder) throws {
        nashiUnimplemented("CGSize.init(from:)")
    }

    public func encode(to encoder: any Encoder) throws {
        nashiUnimplemented("CGSize.encode(to:)")
    }
}

public struct CGVector: Sendable, BitwiseCopyable {
    public var dx: CGFloat
    public var dy: CGFloat

    public init() {
        nashiUnimplemented("CGVector.init()")
    }

    public init(dx: CGFloat, dy: CGFloat) {
        nashiUnimplemented("CGVector.init(dx:dy:)")
    }

    public init(dx: Double, dy: Double) {
        nashiUnimplemented("CGVector.init(dx:dy:)")
    }

    public init(dx: Int, dy: Int) {
        nashiUnimplemented("CGVector.init(dx:dy:)")
    }

    public static var zero: CGVector {
        nashiUnimplemented("CGVector.zero")
    }
}

extension CGVector: Equatable {
    public static func == (lhs: CGVector, rhs: CGVector) -> Bool {
        nashiUnimplemented("CGVector.==(_:_:)")
    }
}

extension CGVector: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CGVector.hash(into:)")
    }
}

extension CGVector: CustomDebugStringConvertible {
    public var debugDescription: String {
        nashiUnimplemented("CGVector.debugDescription")
    }
}

extension CGVector: Codable {
    public init(from decoder: any Decoder) throws {
        nashiUnimplemented("CGVector.init(from:)")
    }

    public func encode(to encoder: any Encoder) throws {
        nashiUnimplemented("CGVector.encode(to:)")
    }
}

public struct CGRect: Sendable, BitwiseCopyable {
    public var origin: CGPoint
    public var size: CGSize

    public init() {
        nashiUnimplemented("CGRect.init()")
    }

    public init(origin: CGPoint, size: CGSize) {
        nashiUnimplemented("CGRect.init(origin:size:)")
    }

    public init(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) {
        nashiUnimplemented("CGRect.init(x:y:width:height:)")
    }

    public init(x: Double, y: Double, width: Double, height: Double) {
        nashiUnimplemented("CGRect.init(x:y:width:height:)")
    }

    public init(x: Int, y: Int, width: Int, height: Int) {
        nashiUnimplemented("CGRect.init(x:y:width:height:)")
    }

    public static var zero: CGRect {
        nashiUnimplemented("CGRect.zero")
    }

    public static var null: CGRect {
        nashiUnimplemented("CGRect.null")
    }

    public static var infinite: CGRect {
        nashiUnimplemented("CGRect.infinite")
    }

    public var width: CGFloat {
        nashiUnimplemented("CGRect.width")
    }

    public var height: CGFloat {
        nashiUnimplemented("CGRect.height")
    }

    public var minX: CGFloat {
        nashiUnimplemented("CGRect.minX")
    }

    public var midX: CGFloat {
        nashiUnimplemented("CGRect.midX")
    }

    public var maxX: CGFloat {
        nashiUnimplemented("CGRect.maxX")
    }

    public var minY: CGFloat {
        nashiUnimplemented("CGRect.minY")
    }

    public var midY: CGFloat {
        nashiUnimplemented("CGRect.midY")
    }

    public var maxY: CGFloat {
        nashiUnimplemented("CGRect.maxY")
    }

    public var isEmpty: Bool {
        nashiUnimplemented("CGRect.isEmpty")
    }

    public var isInfinite: Bool {
        nashiUnimplemented("CGRect.isInfinite")
    }

    public var isNull: Bool {
        nashiUnimplemented("CGRect.isNull")
    }

    public var standardized: CGRect {
        nashiUnimplemented("CGRect.standardized")
    }

    public var integral: CGRect {
        nashiUnimplemented("CGRect.integral")
    }

    public func contains(_ point: CGPoint) -> Bool {
        nashiUnimplemented("CGRect.contains(_:)")
    }

    public func contains(_ rect2: CGRect) -> Bool {
        nashiUnimplemented("CGRect.contains(_:)")
    }

    public func equalTo(_ rect2: CGRect) -> Bool {
        nashiUnimplemented("CGRect.equalTo(_:)")
    }

    public func insetBy(dx: CGFloat, dy: CGFloat) -> CGRect {
        nashiUnimplemented("CGRect.insetBy(dx:dy:)")
    }

    public func offsetBy(dx: CGFloat, dy: CGFloat) -> CGRect {
        nashiUnimplemented("CGRect.offsetBy(dx:dy:)")
    }

    public func union(_ r2: CGRect) -> CGRect {
        nashiUnimplemented("CGRect.union(_:)")
    }

    public func intersection(_ r2: CGRect) -> CGRect {
        nashiUnimplemented("CGRect.intersection(_:)")
    }

    public func intersects(_ rect2: CGRect) -> Bool {
        nashiUnimplemented("CGRect.intersects(_:)")
    }

    public func divided(atDistance: CGFloat, from fromEdge: CGRectEdge) -> (slice: CGRect, remainder: CGRect) {
        nashiUnimplemented("CGRect.divided(atDistance:from:)")
    }

    @available(iOS 18.0, *)
    public var formattedDescription: String {
        nashiUnimplemented("CGRect.formattedDescription")
    }
}

extension CGRect: Equatable {
    public static func == (lhs: CGRect, rhs: CGRect) -> Bool {
        nashiUnimplemented("CGRect.==(_:_:)")
    }
}

extension CGRect: Hashable {
    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("CGRect.hash(into:)")
    }
}

extension CGRect: CustomDebugStringConvertible {
    public var debugDescription: String {
        nashiUnimplemented("CGRect.debugDescription")
    }
}

extension CGRect: CustomReflectable {
    public var customMirror: Mirror {
        nashiUnimplemented("CGRect.customMirror")
    }
}

extension CGRect: Codable {
    public init(from decoder: any Decoder) throws {
        nashiUnimplemented("CGRect.init(from:)")
    }

    public func encode(to encoder: any Encoder) throws {
        nashiUnimplemented("CGRect.encode(to:)")
    }
}

@frozen
public enum CGRectEdge: UInt32, Sendable, BitwiseCopyable {
    case minXEdge
    case minYEdge
    case maxXEdge
    case maxYEdge
}
