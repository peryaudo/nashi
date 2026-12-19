// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGBitmapInfo_byteOrder(_ r: Recorder) {
    let _: WritableKeyPath<CGBitmapInfo, CGImageByteOrderInfo> = \CGBitmapInfo.byteOrder
    r.record("compiles", true)
}
