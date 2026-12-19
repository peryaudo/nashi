// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_indexed_traits_displayP3(_ r: Recorder) {
    var bytes = (0..<(4 * 257)).map { UInt8(($0 * 37 + 17) % 256) }
    let candidate: CGColorSpace? = CGColorSpace(name: CGColorSpace.displayP3)
    guard let source = candidate else {
        r.record("baseAvailable", false)
        return
    }
    let result = bytes.withUnsafeBufferPointer {
        CGColorSpace(indexedBaseSpace: source, last: 2, colorTable: $0.baseAddress!)
    }
    guard let space = result else {
        r.record("accepted", false)
        return
    }
    r.record("wide", space.isWideGamutRGB)
    r.record("output", space.supportsOutput)
    r.record("hdr", space.isHDR())
    r.record("extended", CGColorSpaceUsesExtendedRange(space))
    r.record("itur", CGColorSpaceUsesITUR_2100TF(space))
    r.record("pq", CGColorSpaceIsPQBased(space))
    r.record("hlg", CGColorSpaceIsHLGBased(space))
    r.record("icc", space.copyICCData() != nil)
}
