// SPDX-License-Identifier: Apache-2.0

// Layers, from docs/spec/CoreGraphics/LayersAndConsumers.md.
internal import FoundationEssentials
internal import NashiRuntime

public final class CGLayer: Hashable {
    private let backing: CGContext
    public let size: CGSize

    public init?(_ context: CGContext, size: CGSize, auxiliaryInfo: CFDictionary?) {
        // U1: a side that is not positive makes no layer, and a fraction rounds up.
        guard size.width > 0, size.height > 0,
              let width = Int(exactly: size.width.rounded(.up)),
              let height = Int(exactly: size.height.rounded(.up)),
              let backing = context.layerContext(width: width, height: height) else { return nil }
        self.backing = backing
        self.size = CGSize(width: width, height: height)
    }
    public var context: CGContext? { backing }
    public class var typeID: CFTypeID { UInt(bitPattern: ObjectIdentifier(CGLayer.self)) }
    public static func == (lhs: CGLayer, rhs: CGLayer) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }

    fileprivate var image: CGImage {
        // What drawing a layer of an alpha-only context gives is not observed.
        guard backing.storedAlphaInfo != .alphaOnly, let image = backing.bitmapImage() else { nashiUnimplemented("CGContext.draw(_:in:)") }
        return image
    }
}

extension CGContext {
    public func draw(_ layer: CGLayer, at point: CGPoint) {
        draw(layer, in: CGRect(origin: point, size: layer.size))
    }
    // U8: as the layer's picture is drawn, except that a reduction is not filtered.
    public func draw(_ layer: CGLayer, in rect: CGRect) {
        drawImage(layer.image, in: rect, byTiling: false, forLayer: false, filtersReductions: false)
    }
}
