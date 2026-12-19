// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_byteOrderInfo(_ r: Recorder) {
    let _: (CGImage) -> CGImageByteOrderInfo = { $0.byteOrderInfo }
    r.record("compiles", true)
}
