// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_CGSize_height(_ r: Recorder) {
    let _: (CGSize) -> CGFloat = { $0.height }
    let _: WritableKeyPath<CGSize, CGFloat> = \CGSize.height
    r.record("compiled", true)
}
