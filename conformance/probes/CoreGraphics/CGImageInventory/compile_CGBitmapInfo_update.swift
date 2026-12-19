// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGBitmapInfo_update(_ r: Recorder) {
    let _: (inout CGBitmapInfo, CGBitmapInfo) -> CGBitmapInfo? = { $0.update(with: $1) }
    r.record("compiles", true)
}
