// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_LineMeasure_compile_typealias_CFIndex(_ r: Recorder) {
    let _: Int.Type = CFIndex.self
    let _: CFIndex.Type = Int.self
    r.record("compiled", true)
}
