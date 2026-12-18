// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGRect_size(_ r: Recorder) {
    let _: (CGRect) -> CGSize = { $0.size }
    let _: WritableKeyPath<CGRect, CGSize> = \CGRect.size
    r.record("compiled", true)
}
