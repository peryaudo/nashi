// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/StringMeasurement.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@frozen public struct NSStringDrawingOptions: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: Int
    public init(rawValue: Int) { nashiUnimplemented("NSStringDrawingOptions.init(rawValue:)") }

    public static var usesLineFragmentOrigin: NSStringDrawingOptions {
        nashiUnimplemented("NSStringDrawingOptions.usesLineFragmentOrigin")
    }
    public static var usesFontLeading: NSStringDrawingOptions {
        nashiUnimplemented("NSStringDrawingOptions.usesFontLeading")
    }
    public static var usesDeviceMetrics: NSStringDrawingOptions {
        nashiUnimplemented("NSStringDrawingOptions.usesDeviceMetrics")
    }
    public static var truncatesLastVisibleLine: NSStringDrawingOptions {
        nashiUnimplemented("NSStringDrawingOptions.truncatesLastVisibleLine")
    }
    public static var optionsResolvesNaturalAlignmentWithBaseWritingDirection: NSStringDrawingOptions {
        nashiUnimplemented("NSStringDrawingOptions.optionsResolvesNaturalAlignmentWithBaseWritingDirection")
    }
}

open class NSStringDrawingContext: NSObject {
    open var minimumScaleFactor: CGFloat {
        get { nashiUnimplemented("NSStringDrawingContext.minimumScaleFactor") }
        set { nashiUnimplemented("NSStringDrawingContext.minimumScaleFactor") }
    }
    open var actualScaleFactor: CGFloat { nashiUnimplemented("NSStringDrawingContext.actualScaleFactor") }
    open var totalBounds: CGRect { nashiUnimplemented("NSStringDrawingContext.totalBounds") }
}

extension NSString {
    public func boundingRect(with size: CGSize, options: NSStringDrawingOptions = [],
                             attributes: [NSAttributedString.Key: Any]? = nil,
                             context: NSStringDrawingContext?) -> CGRect {
        nashiUnimplemented("NSString.boundingRect(with:options:attributes:context:)")
    }
}

extension NSAttributedString {
    public func size() -> CGSize {
        nashiUnimplemented("NSAttributedString.size()")
    }
    public func boundingRect(with size: CGSize, options: NSStringDrawingOptions = [],
                             context: NSStringDrawingContext?) -> CGRect {
        nashiUnimplemented("NSAttributedString.boundingRect(with:options:context:)")
    }
}
