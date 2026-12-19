// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_variant_recreated_indexed_4(_ r: Recorder) {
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
    guard let space = result else { r.record("available", false); return }
    let variant: CGColorSpace? = CGColorSpaceCopyBaseColorSpace(space)
    r.record("accepted", variant != nil)
    guard variant != nil else { return }
    r.record("name", variant?.name as String?)
    r.record("model", variant?.model.rawValue)
    r.record("count", variant?.numberOfComponents)
    r.record("equal", variant == space)
    r.record("identical", variant === space)
    r.record("wide", variant?.isWideGamutRGB)
    r.record("output", variant?.supportsOutput)
    r.record("hdr", variant?.isHDR())
    r.record("extended", variant.map { CGColorSpaceUsesExtendedRange($0) })
    r.record("itur", variant.map { CGColorSpaceUsesITUR_2100TF($0) })
    r.record("pq", variant.map { CGColorSpaceIsPQBased($0) })
    r.record("hlg", variant.map { CGColorSpaceIsHLGBased($0) })
}
