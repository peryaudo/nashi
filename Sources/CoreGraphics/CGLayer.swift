// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/CoreGraphics/LayersAndConsumers.md.
public import FoundationEssentials
internal import NashiRuntime

public final class CGLayer: Hashable {
    public init?(_ context: CGContext, size: CGSize, auxiliaryInfo: CFDictionary?) {
        nashiUnimplemented("CGLayer.init(_:size:auxiliaryInfo:)")
    }
    public var context: CGContext? { nashiUnimplemented("CGLayer.context") }
    public var size: CGSize { nashiUnimplemented("CGLayer.size") }
    public class var typeID: CFTypeID { nashiUnimplemented("CGLayer.typeID") }
    public static func == (lhs: CGLayer, rhs: CGLayer) -> Bool { nashiUnimplemented("CGLayer.==(_:_:)") }
    public func hash(into hasher: inout Hasher) { nashiUnimplemented("CGLayer.hash(into:)") }
}

extension CGContext {
    public func draw(_ layer: CGLayer, at point: CGPoint) { nashiUnimplemented("CGContext.draw(_:at:)") }
    public func draw(_ layer: CGLayer, in rect: CGRect) { nashiUnimplemented("CGContext.draw(_:in:)") }
}
