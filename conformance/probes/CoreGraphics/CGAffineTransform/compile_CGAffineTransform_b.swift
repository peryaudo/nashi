// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_b(_ r: Recorder) {
    let _: WritableKeyPath<CGAffineTransform, CGFloat> = \CGAffineTransform.b
    r.record("compiled", true)
}
