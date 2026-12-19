// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_type_CGShading(_ r: Recorder) {
    let _: CGShading.Type = CGShading.self
    r.record("compiles", true)
}
