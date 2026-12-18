// SPDX-License-Identifier: Apache-2.0
import CoreFoundation
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGPoint_formattedDescription(_ r: Recorder) {
    if #available(iOS 18.0, *) {
        let _: (CGPoint) -> String = { $0.formattedDescription }
    }
    r.record("compiled", true)
}
