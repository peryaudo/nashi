// SPDX-License-Identifier: Apache-2.0

// The dashes of a SwiftUI shape: docs/spec/SwiftUI/ShapeKinds.md, U17.

extension Bezier {
    /// The lengths of the chords between equal steps of the parameter.
    func chords(_ count: Int) -> [CGFloat] {
        (0..<count).map { (value(at: CGFloat($0 + 1) / CGFloat(count)) - value(at: CGFloat($0) / CGFloat(count))).magnitude }
    }
}

/// The parameter at a length along the chords, linear within each.
func parameter(atLength target: CGFloat, chords: [CGFloat]) -> CGFloat {
    var rest = target
    for (index, chord) in chords.enumerated() {
        if rest <= chord && chord > 0 { return (CGFloat(index) + rest / chord) / CGFloat(chords.count) }
        rest -= chord
    }
    return 1
}

// Nashi-owned Swift ABI bridge for SwiftUI's dashed shape strokes, as in PathCore.swift. A shape
// measures each curve as five chords, where CGPath's own dashes do not (stroked_style_dashed_path).
@_silgen_name("_NashiSwiftUIPathDashes")
@usableFromInline
internal func nashiSwiftUIPathDashes(_ commands: [(UInt8, [CGPoint])], _ lengths: [CGFloat],
                                     _ phase: CGFloat) -> [(UInt8, [CGPoint])] {
    pathCore(from: commands).dashedCurves(lengths: lengths, phase: phase, chords: 5).elements.map {
        switch $0 {
        case .move(let p): (0, [p])
        case .line(let p): (1, [p])
        case .quad(let c, let p): (2, [c, p])
        case .cubic(let a, let b, let p): (3, [a, b, p])
        case .close: (4, [])
        }
    }
}
