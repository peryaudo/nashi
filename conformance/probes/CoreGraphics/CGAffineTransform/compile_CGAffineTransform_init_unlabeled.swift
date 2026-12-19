// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_init_unlabeled(_ r: Recorder) {
    let _: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat) -> CGAffineTransform = CGAffineTransform.init(_:_:_:_:_:_:)
    r.record("compiled", true)
}
