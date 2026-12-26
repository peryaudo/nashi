// SPDX-License-Identifier: Apache-2.0

extension CGContext {
    /// One byte of coverage for each pixel of the bitmap, the top row first, of the current path filled,
    /// with antialiasing: with `exact` what `fillPath` leaves, else within a level of it along a curve.
    /// SwiftUI's canvas takes it in place of a bitmap drawn and read back (docs/spec/SwiftUI/Canvas.md).
    package func nashiFillCoverage(using rule: CGPathFillRule, exact: Bool) -> [UInt8] {
        let shape = currentPath.finiteContours
        if exact { return rasterCoverage(shape, rule: rule, pathFill: true) }
        return shape.rectangularCoverage(width: pixelWidth, height: pixelHeight, pathFill: true, antialias: true)
            ?? shape.convexCoverage(width: pixelWidth, height: pixelHeight)
            ?? shape.coarseCoverage(width: pixelWidth, height: pixelHeight, rule: rule)
            ?? shape.coverage(width: pixelWidth, height: pixelHeight, rule: rule)
    }
}
