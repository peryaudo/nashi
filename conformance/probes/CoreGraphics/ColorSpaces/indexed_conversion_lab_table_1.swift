// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_indexed_conversion_lab_table_1(_ r: Recorder) {
    let table: [UInt8] = [
        48, 128, 128,
        96, 136, 122,
        144, 119, 136,
        192, 132, 119,
        224, 124, 132,
    ]
    var bytes = table
    bytes += Array(repeating: 0, count: 1028 - bytes.count)
    guard let source = CGColorSpace(name: CGColorSpace.genericLab),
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
    for index in 0...4 {
        let key = String(index)
        let color = CGColor(colorSpace: indexed, components: [CGFloat(index), 1])
        r.record(key + ".accepted", color != nil)
        r.record(key + ".components", color?.components?.map { Double($0) })
        let converted = color?.converted(to: destination, intent: .defaultIntent, options: nil)
        r.record(key + ".converted", converted?.components?.map { Double($0) }, as: .color)
    }
}
