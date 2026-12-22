// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation

private func flat(_ path: [Element]) -> [Double] {
    path.flatMap { e in [Double(e.verb)] + e.points.flatMap { [Double($0.x), Double($0.y)] } }
}

func backend(_ op: Op, _ a: [Element], _ b: [Element], _ evenOdd: Bool) -> [Element] {
    let first = flat(a), second = flat(b)
    var out: UnsafeMutablePointer<Double>? = nil
    var count: Int32 = 0
    let status = trial_op(op.rawValue, first, Int32(first.count), second, Int32(second.count), evenOdd ? 1 : 0, &out, &count)
    if status != 0 { exit(2 + status) }
    var result: [Element] = []
    var i = 0
    while i < Int(count) {
        let verb = Int(out![i])
        i += 1
        var points: [CGPoint] = []
        for _ in 0..<[1, 1, 2, 3, 0][verb] {
            points.append(CGPoint(x: out![i], y: out![i + 1]))
            i += 2
        }
        result.append(Element(verb: verb, points: points))
    }
    free(out)
    return result
}
