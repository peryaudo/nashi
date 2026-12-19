// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_compile_typealias_CGPathApplierFunction(_ r: Recorder) {
    let _: CGPathApplierFunction = { _, _ in }
    r.record("compiled", true)
}
