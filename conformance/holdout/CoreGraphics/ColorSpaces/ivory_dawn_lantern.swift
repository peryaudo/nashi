// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_ivory_dawn_lantern(_ r: Recorder) {
    guard let source = CGColorSpace(name: CGColorSpace.extendedLinearSRGB) else { r.record("available", false); return }
    let result: CGColorSpace? = CGColorSpaceCreateCopyWithStandardRange(source)
    r.record("accepted", result != nil)
    r.record("name", result?.name as String?)
    r.record("model", result?.model.rawValue)
    r.record("equal", result == source)
    r.record("identical", result === source)
}
