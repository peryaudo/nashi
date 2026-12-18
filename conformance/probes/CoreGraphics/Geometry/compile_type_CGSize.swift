// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_Geometry_compile_type_CGSize(_ r: Recorder) {
    let _: CGSize.Type = CGSize.self
    r.record("compiled", true)
}
