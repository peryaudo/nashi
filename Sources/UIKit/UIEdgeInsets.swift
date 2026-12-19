// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIScrollView.md, "Edge insets".
import Foundation
import CoreGraphics
internal import NashiRuntime

public struct UIEdgeInsets: Equatable, Codable, Sendable {
    public var top: CGFloat {
        get { nashiUnimplemented("UIEdgeInsets.top") }
        set { nashiUnimplemented("UIEdgeInsets.top") }
    }
    public var left: CGFloat {
        get { nashiUnimplemented("UIEdgeInsets.left") }
        set { nashiUnimplemented("UIEdgeInsets.left") }
    }
    public var bottom: CGFloat {
        get { nashiUnimplemented("UIEdgeInsets.bottom") }
        set { nashiUnimplemented("UIEdgeInsets.bottom") }
    }
    public var right: CGFloat {
        get { nashiUnimplemented("UIEdgeInsets.right") }
        set { nashiUnimplemented("UIEdgeInsets.right") }
    }
    public static var zero: UIEdgeInsets { nashiUnimplemented("UIEdgeInsets.zero") }
    public init() { nashiUnimplemented("UIEdgeInsets.init()") }
    public init(top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) { nashiUnimplemented("UIEdgeInsets.init(top:left:bottom:right:)") }
    public init(from decoder: any Decoder) throws { nashiUnimplemented("UIEdgeInsets.init(from:)") }
    public func encode(to encoder: any Encoder) throws { nashiUnimplemented("UIEdgeInsets.encode(to:)") }
}

@available(swift, deprecated: 4.2, message: "Use == operator instead.")
public func UIEdgeInsetsEqualToEdgeInsets(_ insets1: UIEdgeInsets, _ insets2: UIEdgeInsets) -> Bool { nashiUnimplemented("UIEdgeInsetsEqualToEdgeInsets(_:_:)") }
