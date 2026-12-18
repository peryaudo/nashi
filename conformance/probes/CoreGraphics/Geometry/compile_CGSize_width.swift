// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGSize_width(_ r: Recorder) {
    let _: (CGSize) -> CGFloat = { $0.width }
    let _: WritableKeyPath<CGSize, CGFloat> = \CGSize.width
    r.record("compiled", true)
}
