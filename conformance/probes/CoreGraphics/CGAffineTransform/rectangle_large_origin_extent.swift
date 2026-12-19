// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_rectangle_large_origin_extent(_ r: Recorder) {
    let rect = CGRect(x: 1e16, y: 2, width: 1, height: 4)
    let t = CGAffineTransform(scaleX: 2, y: 2)
    let v = rect.applying(t)
    let numbers = [Double(v.origin.x), Double(v.origin.y), Double(v.size.width), Double(v.size.height)]
    r.record("rectangle", numbers)
    r.record("bits", numbers.map { String($0.bitPattern, radix: 16) })
    let candidates = [Double(rect.maxX * 2 - rect.minX * 2), Double(rect.size.width * 2)]
    r.record("widthCandidates", candidates)
    r.record("widthCandidateBits", candidates.map { String($0.bitPattern, radix: 16) })
}
