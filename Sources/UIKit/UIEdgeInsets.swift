// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIScrollView.md, "Edge insets".
import Foundation
import CoreGraphics
internal import NashiRuntime

import NashiUIKitTypes

public typealias UIEdgeInsets = NashiUIKitTypes.UIEdgeInsets

extension UIEdgeInsets: @retroactive Equatable, @retroactive Codable {
    public static let zero = UIEdgeInsets()
    public static func == (lhs: UIEdgeInsets, rhs: UIEdgeInsets) -> Bool {
        lhs.top == rhs.top && lhs.left == rhs.left && lhs.bottom == rhs.bottom && lhs.right == rhs.right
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

extension CGRect {
    public func inset(by insets: UIEdgeInsets) -> CGRect { nashiUnimplemented("CGRect.inset(by:)") }
}

extension NSCoder {
    public class func string(for insets: UIEdgeInsets) -> String { nashiUnimplemented("NSCoder.string(for:)") }
    public class func uiEdgeInsets(for string: String) -> UIEdgeInsets { nashiUnimplemented("NSCoder.uiEdgeInsets(for:)") }
}
