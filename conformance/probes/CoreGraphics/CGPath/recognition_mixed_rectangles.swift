// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private func drawRectangle(_ rect: CGRect, into path: CGMutablePath) {
    path.move(to: CGPoint(x: rect.minX, y: rect.minY))
    path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
    path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
    path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
    path.closeSubpath()
}

func probe_CoreGraphics_CGPath_recognition_mixed_rectangles(_ r: Recorder) {
    let first = CGRect(x: 10, y: 20, width: 30, height: 40)
    let second = CGRect(x: 60, y: 70, width: 20, height: 10)
    let builtFirst = CGPath(rect: first, transform: nil)
    let builtSecond = CGPath(rect: second, transform: nil)
    let handFirst = CGMutablePath()
    drawRectangle(first, into: handFirst)
    let handSecond = CGMutablePath()
    drawRectangle(second, into: handSecond)

    let bothBuilt = CGMutablePath()
    bothBuilt.addPath(builtFirst)
    bothBuilt.addPath(builtSecond)
    let bothHand = CGMutablePath()
    bothHand.addPath(handFirst)
    bothHand.addPath(handSecond)
    let builtThenHand = CGMutablePath()
    builtThenHand.addPath(builtFirst)
    builtThenHand.addPath(handSecond)
    let handThenBuilt = CGMutablePath()
    handThenBuilt.addPath(handFirst)
    handThenBuilt.addPath(builtSecond)

    let directBuiltThenHand = CGMutablePath()
    directBuiltThenHand.addRect(first)
    drawRectangle(second, into: directBuiltThenHand)
    let directHandThenBuilt = CGMutablePath()
    drawRectangle(first, into: directHandThenBuilt)
    directHandThenBuilt.addRect(second)

    let paths = [bothBuilt, bothHand, builtThenHand, handThenBuilt, directBuiltThenHand, directHandThenBuilt]
    r.record("recognized", paths.map { $0.isRect(nil) })
    r.record("equal", paths.map { a in paths.map { b in a == b } })
    r.record("hashAgrees", paths.map { a in paths.map { b in a == b ? a.hashValue == b.hashValue : true } })
}
