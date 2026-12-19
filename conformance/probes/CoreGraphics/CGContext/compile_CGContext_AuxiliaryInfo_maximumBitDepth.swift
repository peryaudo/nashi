// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_AuxiliaryInfo_maximumBitDepth(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let _: WritableKeyPath<CGContext.AuxiliaryInfo, CGComponent> = \CGContext.AuxiliaryInfo.maximumBitDepth
    }
    r.record("compiles", true)
}
