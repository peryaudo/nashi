// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_init_a_b_c_d_tx_ty(_ r: Recorder) {
    let _: (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat) -> CGAffineTransform = CGAffineTransform.init(a:b:c:d:tx:ty:)
    r.record("compiled", true)
}
