// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_convertToDeviceSpace_size(_ r: Recorder) {
    let _: (CGContext) -> (CGSize) -> CGSize = CGContext.convertToDeviceSpace(_:)
    r.record("compiles", true)
}
