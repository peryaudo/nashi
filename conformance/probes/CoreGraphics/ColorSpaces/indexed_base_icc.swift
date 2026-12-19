// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_indexed_base_icc(_ r: Recorder) {
    var bytes: [UInt8] = []
    for index in 0..<1028 {
        let value: Int = index * 37 + 17
        bytes.append(UInt8(value % 256))
    }
    let candidate: CGColorSpace? = CGColorSpace(name: CGColorSpace.sRGB).flatMap { $0.copyICCData() }.flatMap { CGColorSpace(iccData: $0) }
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
