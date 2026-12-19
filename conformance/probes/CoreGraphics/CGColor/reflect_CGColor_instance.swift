// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGColor_reflect_CGColor_instance(_ r: Recorder) {
    let color = CGColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.7)
    let erased: Any = color
    r.record("name", String(reflecting: type(of: color)))
    r.record("erasedName", String(reflecting: type(of: erased)))
}
