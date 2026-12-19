// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_golden_jasmine_lantern(_ r: Recorder) {
    guard let source = CGColorSpace(name: CGColorSpace.extendedDisplayP3) else { r.record("available", false); return }
    let result: CGColorSpace? = CGColorSpaceCopyBaseColorSpace(source)
    r.record("accepted", result != nil)
    guard result != nil else { return }
    r.record("name", result?.name as String?)
    r.record("model", result?.model.rawValue)
    r.record("equal", result == source)
    r.record("identical", result === source)
}
