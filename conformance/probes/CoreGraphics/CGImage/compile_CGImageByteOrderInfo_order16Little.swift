// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImageByteOrderInfo_order16Little(_ r: Recorder) {
    let _: CGImageByteOrderInfo = CGImageByteOrderInfo.order16Little
    r.record("compiles", true)
}
