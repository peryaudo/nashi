// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_compile_CGAffineTransform_init(_ r: Recorder) {
    let _: () -> CGAffineTransform = { CGAffineTransform() }
    r.record("compiled", true)
}
