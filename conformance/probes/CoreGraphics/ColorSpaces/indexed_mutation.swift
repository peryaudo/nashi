// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_indexed_mutation(_ r: Recorder) {
    var bytes = (0..<(4 * 257)).map { UInt8(($0 * 37 + 17) % 256) }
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
