// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_indexed_base_indexed(_ r: Recorder) {
    var bytes = (0..<(4 * 257)).map { UInt8(($0 * 37 + 17) % 256) }
    let candidate: CGColorSpace? = CGColorSpace(name: CGColorSpace.sRGB).flatMap { original in bytes.withUnsafeBufferPointer { CGColorSpace(indexedBaseSpace: original, last: 2, colorTable: $0.baseAddress!) } }
    guard let source = candidate else {
        r.record("baseAvailable", false)
        return
    }
    let result = bytes.withUnsafeBufferPointer {
        CGColorSpace(indexedBaseSpace: source, last: 2, colorTable: $0.baseAddress!)
    }
    r.record("accepted", result != nil)
    r.record("name", result?.name as String?)
    r.record("model", result?.model.rawValue)
    r.record("count", result?.numberOfComponents)
    r.record("baseName", result?.baseColorSpace?.name as String?)
    r.record("baseEqual", result?.baseColorSpace == source)
    r.record("baseIdentical", result?.baseColorSpace === source)
    r.record("table", result?.colorTable?.map(Int.init))
}
