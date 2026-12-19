// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_components_layout(_ r: Recorder) {
    r.record("size", MemoryLayout<CGAffineTransformComponents>.size)
    r.record("stride", MemoryLayout<CGAffineTransformComponents>.stride)
    r.record("alignment", MemoryLayout<CGAffineTransformComponents>.alignment)
}
