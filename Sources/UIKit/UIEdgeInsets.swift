// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIScrollView.md, "Edge insets".
import Foundation
import CoreGraphics
internal import NashiRuntime

@frozen public struct UIEdgeInsets: Equatable, Codable, Sendable, BitwiseCopyable {
    public var top: CGFloat
    public var left: CGFloat
    public var bottom: CGFloat
    public var right: CGFloat
    public static let zero = UIEdgeInsets()
    public init() { self.init(top: 0, left: 0, bottom: 0, right: 0) }
    public init(top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) {
        self.top = top
        self.left = left
        self.bottom = bottom
        self.right = right
    }
    public init(from decoder: any Decoder) throws {
        var container = try decoder.unkeyedContainer()
        self.init(top: try container.decode(CGFloat.self), left: try container.decode(CGFloat.self),
                  bottom: try container.decode(CGFloat.self), right: try container.decode(CGFloat.self))
    }
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(top)
        try container.encode(left)
        try container.encode(bottom)
        try container.encode(right)
    }
}

@available(swift, deprecated: 4.2, message: "Use == operator instead.")
public func UIEdgeInsetsEqualToEdgeInsets(_ insets1: UIEdgeInsets, _ insets2: UIEdgeInsets) -> Bool { insets1 == insets2 }
