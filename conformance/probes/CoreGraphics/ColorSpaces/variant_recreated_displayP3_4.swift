// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_variant_recreated_displayP3_4(_ r: Recorder) {
    guard let source = CGColorSpace(name: CGColorSpace.displayP3), let profile = source.copyICCData() as Data? else {
        r.record("available", false)
        return
    }
    guard let space = CGColorSpace(iccData: profile as CFData) else { r.record("available", false); return }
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
