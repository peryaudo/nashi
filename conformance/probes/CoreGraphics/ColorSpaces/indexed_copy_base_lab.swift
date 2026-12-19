// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_indexed_copy_base_lab(_ r: Recorder) {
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
    let property = indexed.baseColorSpace
    let copy: CGColorSpace? = CGColorSpaceCopyBaseColorSpace(indexed)
    r.record("propertyPresent", property != nil)
    r.record("copyPresent", copy != nil)
    r.record("propertyEqualSource", property == source)
    r.record("propertyIdenticalSource", property === source)
    guard copy != nil else { return }
    r.record("copyEqualSource", copy == source)
    r.record("copyIdenticalSource", copy === source)
    r.record("copyEqualProperty", copy == property)
    r.record("copyIdenticalProperty", copy === property)
}
