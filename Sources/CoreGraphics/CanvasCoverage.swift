// SPDX-License-Identifier: Apache-2.0

extension CGContext {
    /// One byte of coverage for each pixel of the bitmap, the top row first, of the current path filled,
    /// with antialiasing; a curved edge is within a few levels of `fillPath`'s.
    /// SwiftUI's canvas takes it in place of a bitmap drawn and read back (docs/spec/SwiftUI/Canvas.md).
    package func nashiFillCoverage(using rule: CGPathFillRule) -> [UInt8] {
        let shape = currentPath.finiteContours
        return shape.rectangularCoverage(width: pixelWidth, height: pixelHeight, pathFill: true, antialias: true)
            ?? shape.coarseCoverage(width: pixelWidth, height: pixelHeight, rule: rule)
            ?? shape.coverage(width: pixelWidth, height: pixelHeight, rule: rule)
    }
}
