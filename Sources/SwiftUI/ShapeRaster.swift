// SPDX-License-Identifier: Apache-2.0

// The picture of a shape a node has drawn, kept so that it is worked out once.
import CoreGraphics

/// A shape's picture and all that decides its pixels.
internal struct ShapeRaster {
    struct Key: Equatable {
        let elements: [Path.Element]
        let operation: ShapeOperation
        let color: CGColor?
        let gradient: ResolvedGradient?
        let mapping: CGRect
        let region: CGRect
        let scale: CGFloat
    }

    let key: Key
    let image: CGImage
}
