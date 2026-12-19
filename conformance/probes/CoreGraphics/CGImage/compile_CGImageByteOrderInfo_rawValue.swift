// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImageByteOrderInfo_rawValue(_ r: Recorder) {
    let _: (CGImageByteOrderInfo) -> UInt32 = { $0.rawValue }
    r.record("compiles", true)
}
