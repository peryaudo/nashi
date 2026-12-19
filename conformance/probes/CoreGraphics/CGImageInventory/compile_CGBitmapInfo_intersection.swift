// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGBitmapInfo_intersection(_ r: Recorder) {
    let _: (CGBitmapInfo, CGBitmapInfo) -> CGBitmapInfo = { $0.intersection($1) }
    r.record("compiles", true)
}
