// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImageByteOrderInfo_orderMask(_ r: Recorder) {
    let _: CGImageByteOrderInfo = CGImageByteOrderInfo.orderMask
    r.record("compiles", true)
}
