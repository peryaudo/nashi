// SPDX-License-Identifier: Apache-2.0

// The picture of a shape a node has drawn, kept so that it is rasterized once.
import CoreGraphics

/// The coverage and color of one path: all that decides its pixels, and the pixels.
internal struct ShapeRaster {
    let elements: [Path.Element]
    let operation: ShapeOperation
    let color: CGColor
    let region: CGRect
    let scale: CGFloat
    let image: CGImage

    /// The pixels of `path`, taken from `kept` where it holds them and put there otherwise.
    static func image(of path: Path, operation: ShapeOperation, color: CGColor, region: CGRect, scale: CGFloat,
                      kept: inout ShapeRaster?) -> CGImage? {
        if let kept, kept.scale == scale, kept.region == region, kept.color == color,
           kept.operation == operation, kept.elements == path.elements {
            return kept.image
        }
        guard let image = path.image(operation, color: color, region: region, scale: scale) else { return nil }
        kept = ShapeRaster(elements: path.elements, operation: operation, color: color,
                           region: region, scale: scale, image: image)
        return image
    }
}
