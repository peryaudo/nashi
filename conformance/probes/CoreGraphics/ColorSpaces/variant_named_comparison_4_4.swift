// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_variant_named_comparison_4_4(_ r: Recorder) {
    let candidates: [(String, CGColorSpace?)] = [
        ("genericGrayGamma2_2", CGColorSpace(name: CGColorSpace.genericGrayGamma2_2)),
        ("linearGray", CGColorSpace(name: CGColorSpace.linearGray)),
        ("extendedGray", CGColorSpace(name: CGColorSpace.extendedGray)),
        ("extendedLinearGray", CGColorSpace(name: CGColorSpace.extendedLinearGray)),
    ]
    for (key, candidate) in candidates {
        guard let source = candidate else { r.record(key, nil); continue }
        let variant: CGColorSpace? = CGColorSpaceCreateCopyWithStandardRange(source)
        guard let variant else { r.record(key, nil); continue }
        let equalNames = candidates.compactMap { name, target in variant == target ? name : nil }
        let identicalNames = candidates.compactMap { name, target in variant === target ? name : nil }
        r.record(key + ".equal", equalNames)
        r.record(key + ".identical", identicalNames)
        r.record(key + ".name", variant.name as String?)
    }
}
