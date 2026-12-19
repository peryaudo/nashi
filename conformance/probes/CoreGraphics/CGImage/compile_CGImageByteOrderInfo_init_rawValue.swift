// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImageByteOrderInfo_init_rawValue(_ r: Recorder) {
    let _: (UInt32) -> CGImageByteOrderInfo? = { a0 in CGImageByteOrderInfo(rawValue: a0) }
    r.record("compiles", true)
}
