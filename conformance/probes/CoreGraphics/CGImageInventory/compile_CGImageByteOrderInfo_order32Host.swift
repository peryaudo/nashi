// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImageByteOrderInfo_order32Host(_ r: Recorder) {
    let _: CGImageByteOrderInfo = CGImageByteOrderInfo.order32Host
    r.record("compiles", true)
}
