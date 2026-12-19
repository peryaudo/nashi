// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_indexed_mutation(_ r: Recorder) {
    var bytes: [UInt8] = []
    for index in 0..<1028 {
        let value: Int = index * 37 + 17
        bytes.append(UInt8(value % 256))
    }
    let candidate: CGColorSpace? = CGColorSpace(name: CGColorSpace.sRGB)
    guard let source = candidate else {
        r.record("baseAvailable", false)
        return
    }
    let result = bytes.withUnsafeBufferPointer {
        CGColorSpace(indexedBaseSpace: source, last: 2, colorTable: $0.baseAddress!)
    }
    let before = result?.colorTable
    bytes[0] = 255
    r.record("accepted", result != nil)
    r.record("tableUnchanged", result?.colorTable == before)
}
