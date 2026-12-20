// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIScrollView.md, "Edge insets".
import Foundation
import CoreGraphics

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
    public func inset(by insets: UIEdgeInsets) -> CGRect {
        CGRect(x: origin.x + insets.left, y: origin.y + insets.top,
               width: size.width - (insets.left + insets.right),
               height: size.height - (insets.top + insets.bottom))
    }
}

extension NSCoder {
    public class func string(for insets: UIEdgeInsets) -> String {
        let fields = [insets.top, insets.left, insets.bottom, insets.right]
        return "{" + fields.map { String(format: "%.17g", Double($0)) }.joined(separator: ", ") + "}"
    }

    public class func uiEdgeInsets(for string: String) -> UIEdgeInsets {
        guard let start = string.firstIndex(of: "{") else { return .zero }
        let text = string[string.index(after: start)...]
        guard let end = text.firstIndex(of: "}") else { return .zero }
        let fields = text[..<end].split(separator: ",", omittingEmptySubsequences: false)
        guard fields.count >= 4, fields.prefix(4).allSatisfy({ !$0.isEmpty }) else { return .zero }
        let values = fields.prefix(4).map { CGFloat((String($0) as NSString).doubleValue) }
        return UIEdgeInsets(top: values[0], left: values[1], bottom: values[2], right: values[3])
    }
}
