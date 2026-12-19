// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_convertToDeviceSpace_point(_ r: Recorder) {
    let _: (CGContext) -> (CGPoint) -> CGPoint = CGContext.convertToDeviceSpace(_:)
    r.record("compiles", true)
}
