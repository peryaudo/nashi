// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_reflect_CGColorSpace_instance(_ r: Recorder) {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let erased: Any = space
    r.record("name", String(reflecting: type(of: space)))
    r.record("erasedName", String(reflecting: type(of: erased)))
}
