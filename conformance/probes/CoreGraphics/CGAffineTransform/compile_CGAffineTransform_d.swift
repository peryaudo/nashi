// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_d(_ r: Recorder) {
    let _: WritableKeyPath<CGAffineTransform, CGFloat> = \CGAffineTransform.d
    r.record("compiled", true)
}
