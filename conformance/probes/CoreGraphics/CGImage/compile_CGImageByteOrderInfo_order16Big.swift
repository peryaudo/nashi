// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImageByteOrderInfo_order16Big(_ r: Recorder) {
    let _: CGImageByteOrderInfo = CGImageByteOrderInfo.order16Big
    r.record("compiles", true)
}
