// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_CGPath_boundingBoxOfPath(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: .zero)
    let _: CGRect = p.boundingBoxOfPath
    r.record("compiled", true)
}
