// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_convertToDeviceSpace_rect(_ r: Recorder) {
    let _: (CGContext) -> (CGRect) -> CGRect = CGContext.convertToDeviceSpace(_:)
    r.record("compiles", true)
}
