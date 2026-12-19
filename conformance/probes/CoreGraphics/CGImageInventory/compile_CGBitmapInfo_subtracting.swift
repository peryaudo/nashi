// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGBitmapInfo_subtracting(_ r: Recorder) {
    let _: (CGBitmapInfo, CGBitmapInfo) -> CGBitmapInfo = { $0.subtracting($1) }
    r.record("compiles", true)
}
