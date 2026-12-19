// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImageByteOrderInfo_orderDefault(_ r: Recorder) {
    let _: CGImageByteOrderInfo = CGImageByteOrderInfo.orderDefault
    r.record("compiles", true)
}
