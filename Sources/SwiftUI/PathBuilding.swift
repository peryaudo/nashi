// SPDX-License-Identifier: Apache-2.0

// Building, transforming, stroking and trimming paths: docs/spec/SwiftUI/PathBuilding.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

// Give an opaque declaration a concrete result type while retaining its trap.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

public extension Path {
    mutating func addLines(_ lines: [CGPoint]) { nashiUnimplemented("Path.addLines(_:)") }
    mutating func addCurve(to end: CGPoint, control1: CGPoint, control2: CGPoint) {
        nashiUnimplemented("Path.addCurve(to:control1:control2:)")
    }
    mutating func addQuadCurve(to end: CGPoint, control: CGPoint) {
        nashiUnimplemented("Path.addQuadCurve(to:control:)")
    }
    mutating func addArc(center: CGPoint, radius: CGFloat, startAngle: Angle, endAngle: Angle, clockwise: Bool,
                         transform: CGAffineTransform = .identity) {
        nashiUnimplemented("Path.addArc(center:radius:startAngle:endAngle:clockwise:transform:)")
    }
    mutating func addArc(tangent1End: CGPoint, tangent2End: CGPoint, radius: CGFloat,
                         transform: CGAffineTransform = .identity) {
        nashiUnimplemented("Path.addArc(tangent1End:tangent2End:radius:transform:)")
    }
    mutating func addRelativeArc(center: CGPoint, radius: CGFloat, startAngle: Angle, delta: Angle,
                                 transform: CGAffineTransform = .identity) {
        nashiUnimplemented("Path.addRelativeArc(center:radius:startAngle:delta:transform:)")
    }
    mutating func addEllipse(in rect: CGRect, transform: CGAffineTransform = .identity) {
        nashiUnimplemented("Path.addEllipse(in:transform:)")
    }
    mutating func addRects(_ rects: [CGRect], transform: CGAffineTransform = .identity) {
        nashiUnimplemented("Path.addRects(_:transform:)")
    }
    mutating func addPath(_ path: Path, transform: CGAffineTransform = .identity) {
        nashiUnimplemented("Path.addPath(_:transform:)")
    }
    func applying(_ transform: CGAffineTransform) -> Path { nashiUnimplemented("Path.applying(_:)") }
    func offsetBy(dx: CGFloat, dy: CGFloat) -> Path { nashiUnimplemented("Path.offsetBy(dx:dy:)") }
    func strokedPath(_ style: StrokeStyle) -> Path { nashiUnimplemented("Path.strokedPath(_:)") }
    func trimmedPath(from: CGFloat, to: CGFloat) -> Path { nashiUnimplemented("Path.trimmedPath(from:to:)") }
}

public extension Shape {
    nonisolated func trim(from startFraction: CGFloat = 0, to endFraction: CGFloat = 1) -> some Shape {
        return nashiUnimplemented("Shape.trim(from:to:)", returning: Path.self)
    }
}
