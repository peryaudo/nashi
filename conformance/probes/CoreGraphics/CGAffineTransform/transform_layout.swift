// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_transform_layout(_ r: Recorder) {
    r.record("size", MemoryLayout<CGAffineTransform>.size)
    r.record("stride", MemoryLayout<CGAffineTransform>.stride)
    r.record("alignment", MemoryLayout<CGAffineTransform>.alignment)
}
