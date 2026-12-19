// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_a(_ r: Recorder) {
    let _: WritableKeyPath<CGAffineTransform, CGFloat> = \CGAffineTransform.a
    r.record("compiled", true)
}
