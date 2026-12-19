// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_variant_named_comparison_3_4(_ r: Recorder) {
    let candidates: [(String, CGColorSpace?)] = [
        ("itur_2020", CGColorSpace(name: CGColorSpace.itur_2020)),
        ("linearITUR_2020", CGColorSpace(name: CGColorSpace.linearITUR_2020)),
        ("extendedITUR_2020", CGColorSpace(name: CGColorSpace.extendedITUR_2020)),
        ("extendedLinearITUR_2020", CGColorSpace(name: CGColorSpace.extendedLinearITUR_2020)),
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
