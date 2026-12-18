// SPDX-License-Identifier: Apache-2.0

// The geometry types of Core Graphics (docs/spec/CoreGraphics/Geometry.md).
import NashiRuntime

@frozen
public struct CGPoint: Sendable, BitwiseCopyable {
    public var x: CGFloat
    public var y: CGFloat

    public init() {
        self.init(x: CGFloat.zero, y: CGFloat.zero)
    }

    public init(x: CGFloat, y: CGFloat) {
        self.x = x
        self.y = y
    }

    public init(x: Double, y: Double) {
        self.init(x: CGFloat(x), y: CGFloat(y))
    }

    public init(x: Int, y: Int) {
        self.init(x: CGFloat(x), y: CGFloat(y))
    }

    public static var zero: CGPoint {
        CGPoint()
    }

    public func equalTo(_ point2: CGPoint) -> Bool {
        self == point2
    }
}

extension CGPoint: Equatable {
    public static func == (lhs: CGPoint, rhs: CGPoint) -> Bool {
        lhs.x == rhs.x && lhs.y == rhs.y
    }
}

extension CGPoint: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(x)
        hasher.combine(y)
    }
}

extension CGPoint: CustomDebugStringConvertible {
    public var debugDescription: String {
        "(\(x), \(y))"
    }
}

extension CGPoint: CustomReflectable {
    public var customMirror: Mirror {
        Mirror(self, children: [(label: "x", value: x as Any), (label: "y", value: y as Any)], displayStyle: .struct)
    }
}

extension CGPoint: Codable {
    public init(from decoder: any Decoder) throws {
        var container = try decoder.unkeyedContainer()
        x = try container.decode(CGFloat.self)
        y = try container.decode(CGFloat.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(x)
        try container.encode(y)
    }
}

@frozen
public struct CGSize: Sendable, BitwiseCopyable {
    public var width: CGFloat
    public var height: CGFloat

    public init() {
        self.init(width: CGFloat.zero, height: CGFloat.zero)
    }

    public init(width: CGFloat, height: CGFloat) {
        self.width = width
        self.height = height
    }

    public init(width: Double, height: Double) {
        self.init(width: CGFloat(width), height: CGFloat(height))
    }

    public init(width: Int, height: Int) {
        self.init(width: CGFloat(width), height: CGFloat(height))
    }

    public static var zero: CGSize {
        CGSize()
    }

    public func equalTo(_ size2: CGSize) -> Bool {
        self == size2
    }
}

extension CGSize: Equatable {
    public static func == (lhs: CGSize, rhs: CGSize) -> Bool {
        lhs.width == rhs.width && lhs.height == rhs.height
    }
}

extension CGSize: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(width)
        hasher.combine(height)
    }
}

extension CGSize: CustomDebugStringConvertible {
    public var debugDescription: String {
        "(\(width), \(height))"
    }
}

extension CGSize: CustomReflectable {
    public var customMirror: Mirror {
        Mirror(self, children: [(label: "width", value: width as Any), (label: "height", value: height as Any)], displayStyle: .struct)
    }
}

extension CGSize: Codable {
    public init(from decoder: any Decoder) throws {
        var container = try decoder.unkeyedContainer()
        width = try container.decode(CGFloat.self)
        height = try container.decode(CGFloat.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(width)
        try container.encode(height)
    }
}

@frozen
public struct CGVector: Sendable, BitwiseCopyable {
    public var dx: CGFloat
    public var dy: CGFloat

    public init() {
        self.init(dx: CGFloat.zero, dy: CGFloat.zero)
    }

    public init(dx: CGFloat, dy: CGFloat) {
        self.dx = dx
        self.dy = dy
    }

    public init(dx: Double, dy: Double) {
        self.init(dx: CGFloat(dx), dy: CGFloat(dy))
    }

    public init(dx: Int, dy: Int) {
        self.init(dx: CGFloat(dx), dy: CGFloat(dy))
    }

    public static var zero: CGVector {
        CGVector()
    }
}

extension CGVector: Equatable {
    public static func == (lhs: CGVector, rhs: CGVector) -> Bool {
        lhs.dx == rhs.dx && lhs.dy == rhs.dy
    }
}

extension CGVector: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(dx)
        hasher.combine(dy)
    }
}

extension CGVector: CustomDebugStringConvertible {
    public var debugDescription: String {
        "(\(dx), \(dy))"
    }
}

extension CGVector: Codable {
    public init(from decoder: any Decoder) throws {
        var container = try decoder.unkeyedContainer()
        dx = try container.decode(CGFloat.self)
        dy = try container.decode(CGFloat.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(dx)
        try container.encode(dy)
    }
}

@frozen
public struct CGRect: Sendable, BitwiseCopyable {
    public var origin: CGPoint
    public var size: CGSize

    public init() {
        self.init(origin: .zero, size: .zero)
    }

    public init(origin: CGPoint, size: CGSize) {
        self.origin = origin
        self.size = size
    }

    public init(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) {
        self.init(origin: CGPoint(x: x, y: y), size: CGSize(width: width, height: height))
    }

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.init(x: CGFloat(x), y: CGFloat(y), width: CGFloat(width), height: CGFloat(height))
    }

    public init(x: Int, y: Int, width: Int, height: Int) {
        self.init(x: CGFloat(x), y: CGFloat(y), width: CGFloat(width), height: CGFloat(height))
    }

    public static var zero: CGRect {
        CGRect()
    }

    public static var null: CGRect {
        CGRect(x: CGFloat.infinity, y: CGFloat.infinity, width: 0, height: 0)
    }

    public static var infinite: CGRect {
        let extent = CGFloat.greatestFiniteMagnitude
        return CGRect(x: -extent / 2, y: -extent / 2, width: extent, height: extent)
    }

    public var width: CGFloat {
        size.width < 0 ? -size.width : size.width
    }

    public var height: CGFloat {
        size.height < 0 ? -size.height : size.height
    }

    public var minX: CGFloat {
        size.width < 0 ? origin.x + size.width : origin.x
    }

    public var midX: CGFloat {
        minX + width / 2
    }

    public var maxX: CGFloat {
        size.width <= 0 ? origin.x : origin.x + size.width
    }

    public var minY: CGFloat {
        size.height < 0 ? origin.y + size.height : origin.y
    }

    public var midY: CGFloat {
        minY + height / 2
    }

    public var maxY: CGFloat {
        size.height <= 0 ? origin.y : origin.y + size.height
    }

    public var isEmpty: Bool {
        isNull || width == 0 || height == 0
    }

    public var isInfinite: Bool {
        origin == CGRect.infinite.origin && size == CGRect.infinite.size
    }

    public var isNull: Bool {
        origin.x == .infinity || origin.y == .infinity
    }

    public var standardized: CGRect {
        if isNull { return .null }
        return CGRect(x: minX, y: minY, width: width, height: height)
    }

    public var integral: CGRect {
        if isNull || isInfinite { return self }
        let x = minX.rounded(.down), y = minY.rounded(.down)
        return CGRect(x: x, y: y, width: maxX.rounded(.up) - x, height: maxY.rounded(.up) - y)
    }

    public func contains(_ point: CGPoint) -> Bool {
        !isEmpty && point.x >= minX && point.x < maxX && point.y >= minY && point.y < maxY
    }

    public func contains(_ rect2: CGRect) -> Bool {
        if rect2.isNull { return true }
        if isNull { return false }
        return rect2.minX >= minX && rect2.maxX <= maxX &&
            rect2.minY >= minY && rect2.maxY <= maxY
    }

    public func equalTo(_ rect2: CGRect) -> Bool {
        self == rect2
    }

    public func insetBy(dx: CGFloat, dy: CGFloat) -> CGRect {
        if isNull || isInfinite { return self }
        let w = width - 2 * dx, h = height - 2 * dy
        guard w >= 0, h >= 0 else { return .null }
        return CGRect(x: minX + dx, y: minY + dy, width: w, height: h)
    }

    public func offsetBy(dx: CGFloat, dy: CGFloat) -> CGRect {
        if isNull || isInfinite { return self }
        return CGRect(x: minX + dx, y: minY + dy, width: width, height: height)
    }

    public func union(_ r2: CGRect) -> CGRect {
        if isNull { return r2 }
        if r2.isNull { return self }
        if isInfinite || r2.isInfinite { return .infinite }
        let x = min(minX, r2.minX), y = min(minY, r2.minY)
        return CGRect(x: x, y: y, width: max(maxX, r2.maxX) - x, height: max(maxY, r2.maxY) - y)
    }

    public func intersection(_ r2: CGRect) -> CGRect {
        if isNull || r2.isNull { return .null }
        if isInfinite { return r2.standardized }
        if r2.isInfinite { return standardized }
        let x = max(minX, r2.minX), y = max(minY, r2.minY)
        let w = min(maxX, r2.maxX) - x, h = min(maxY, r2.maxY) - y
        guard w >= 0, h >= 0 else { return .null }
        return CGRect(x: x, y: y, width: w, height: h)
    }

    public func intersects(_ rect2: CGRect) -> Bool {
        if isNull || rect2.isNull { return false }
        if isInfinite || rect2.isInfinite { return true }
        return !(maxX <= rect2.minX || rect2.maxX <= minX ||
            maxY <= rect2.minY || rect2.maxY <= minY)
    }

    public func divided(atDistance: CGFloat, from fromEdge: CGRectEdge) -> (slice: CGRect, remainder: CGRect) {
        if isNull { return (.null, .null) }
        let rect = standardized
        let horizontal = fromEdge == .minXEdge || fromEdge == .maxXEdge
        let extent = horizontal ? width : height
        let distance = atDistance < 0 ? 0 : (atDistance > extent ? extent : atDistance)
        var slice = rect
        var remainder = rect
        switch fromEdge {
        case .minXEdge:
            slice.size.width = distance
            remainder.origin.x += distance
            remainder.size.width -= distance
        case .maxXEdge:
            slice.origin.x = maxX - distance
            slice.size.width = distance
            remainder.size.width -= distance
        case .minYEdge:
            slice.size.height = distance
            remainder.origin.y += distance
            remainder.size.height -= distance
        case .maxYEdge:
            slice.origin.y = maxY - distance
            slice.size.height = distance
            remainder.size.height -= distance
        default:
            nashiUnimplemented("CGRect.divided(atDistance:from:)")
        }
        return (slice, remainder)
    }
}

extension CGRect: Equatable {
    public static func == (lhs: CGRect, rhs: CGRect) -> Bool {
        if lhs.isNull || rhs.isNull { return lhs.isNull && rhs.isNull }
        let a = lhs.standardized, b = rhs.standardized
        return a.origin == b.origin && a.size == b.size
    }
}

extension CGRect: Hashable {
    public func hash(into hasher: inout Hasher) {
        let rect = standardized
        hasher.combine(rect.origin)
        hasher.combine(rect.size)
    }
}

extension CGRect: CustomDebugStringConvertible {
    public var debugDescription: String {
        "(\(origin.x), \(origin.y), \(size.width), \(size.height))"
    }
}

extension CGRect: CustomReflectable {
    public var customMirror: Mirror {
        Mirror(self, children: [(label: "origin", value: origin as Any), (label: "size", value: size as Any)], displayStyle: .struct)
    }
}

extension CGRect: Codable {
    public init(from decoder: any Decoder) throws {
        var container = try decoder.unkeyedContainer()
        origin = try container.decode(CGPoint.self)
        size = try container.decode(CGSize.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(origin)
        try container.encode(size)
    }
}

@frozen
public struct CGRectEdge: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init?(rawValue: UInt32) {
        self.rawValue = rawValue
    }

    public static let minXEdge = CGRectEdge(rawValue: 0)!
    public static let minYEdge = CGRectEdge(rawValue: 1)!
    public static let maxXEdge = CGRectEdge(rawValue: 2)!
    public static let maxYEdge = CGRectEdge(rawValue: 3)!
}
