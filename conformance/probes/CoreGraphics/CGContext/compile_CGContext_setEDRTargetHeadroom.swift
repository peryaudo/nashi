// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_setEDRTargetHeadroom(_ r: Recorder) {
    if #available(iOS 18.0, macOS 15.0, *) {
        let _: (CGContext) -> (Float) -> Bool = CGContext.setEDRTargetHeadroom(_:)
    }
    r.record("compiles", true)
}
