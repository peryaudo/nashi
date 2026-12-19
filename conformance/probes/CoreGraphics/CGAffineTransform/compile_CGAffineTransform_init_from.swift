// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_init_from(_ r: Recorder) {
    let _: (any Decoder) throws -> CGAffineTransform = CGAffineTransform.init(from:)
    r.record("compiled", true)
}
