// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_variant_named_comparison_2_4(_ r: Recorder) {
    let candidates: [(String, CGColorSpace?)] = [
        ("displayP3", CGColorSpace(name: CGColorSpace.displayP3)),
        ("linearDisplayP3", CGColorSpace(name: CGColorSpace.linearDisplayP3)),
        ("extendedDisplayP3", CGColorSpace(name: CGColorSpace.extendedDisplayP3)),
        ("extendedLinearDisplayP3", CGColorSpace(name: CGColorSpace.extendedLinearDisplayP3)),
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
