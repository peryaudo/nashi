// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_indexed_conversion_srgb_negative_infinity(_ r: Recorder) {
    let table: [UInt8] = [
        11, 43, 97,
        123, 18, 201,
        72, 155, 6,
        244, 81, 36,
        19, 222, 167,
    ]
    var bytes = table
    bytes += Array(repeating: 0, count: 1028 - bytes.count)
    guard let source = CGColorSpace(name: CGColorSpace.sRGB),
          let destination = CGColorSpace(name: CGColorSpace.sRGB) else {
        r.record("available", false)
        return
    }
    let indexed = bytes.withUnsafeBufferPointer {
        CGColorSpace(indexedBaseSpace: source, last: 4, colorTable: $0.baseAddress!)
    }
    r.record("table", table.map { Int($0) })
    guard let indexed else {
        r.record("accepted", false)
        return
    }
    r.record("savedTable", indexed.colorTable?.map { Int($0) })
    let color = CGColor(colorSpace: indexed, components: [-CGFloat.infinity, 1])
    r.record("index" + ".accepted", color != nil)
    r.record("index" + ".components", color?.components?.map { Double($0) })
    let converted = color?.converted(to: destination, intent: .defaultIntent, options: nil)
    r.record("index" + ".converted", converted?.components?.map { Double($0) })
}
