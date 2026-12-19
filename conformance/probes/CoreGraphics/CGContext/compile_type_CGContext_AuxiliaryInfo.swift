// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_type_CGContext_AuxiliaryInfo(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let _: CGContext.AuxiliaryInfo.Type = CGContext.AuxiliaryInfo.self
    }
    r.record("compiles", true)
}
