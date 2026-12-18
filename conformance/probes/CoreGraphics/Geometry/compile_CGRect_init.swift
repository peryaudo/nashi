// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_init(_ r: Recorder) {
    let _: () -> CGRect = CGRect.init()
    r.record("compiled", true)
}
