// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

private nonisolated(unsafe) var nilInfoCalls = 0

func probe_CoreGraphics_CGPath_callback_info(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: CGPoint(x: 4, y: 7))
    p.addLine(to: CGPoint(x: 8, y: 9))
    var count = 0
    let callback: CGPathApplierFunction = { info, _ in
        if let info {
            info.assumingMemoryBound(to: Int.self).pointee += 1
        } else {
            nilInfoCalls += 1
        }
    }
    withUnsafeMutablePointer(to: &count) { p.apply(info: UnsafeMutableRawPointer($0), function: callback) }
    r.record("count", count)
    let saved = nilInfoCalls
    defer { nilInfoCalls = saved }
    nilInfoCalls = 0
    p.apply(info: nil, function: callback)
    r.record("nilInfoCalls", nilInfoCalls)
}
