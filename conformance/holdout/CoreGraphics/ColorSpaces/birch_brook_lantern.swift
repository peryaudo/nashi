// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_birch_brook_lantern(_ r: Recorder) {
    guard let space = CGColorSpace(name: CGColorSpace.extendedLinearITUR_2020) else { r.record("accepted", false); return }
    r.record("wide", space.isWideGamutRGB)
    r.record("output", space.supportsOutput)
    r.record("hdr", space.isHDR())
    r.record("extended", CGColorSpaceUsesExtendedRange(space))
    r.record("itur", CGColorSpaceUsesITUR_2100TF(space))
    r.record("pq", CGColorSpaceIsPQBased(space))
    r.record("hlg", CGColorSpaceIsHLGBased(space))
}
