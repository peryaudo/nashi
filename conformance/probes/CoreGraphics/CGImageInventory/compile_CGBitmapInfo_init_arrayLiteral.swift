// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGBitmapInfo_init_arrayLiteral(_ r: Recorder) {
    let _: (CGBitmapInfo, CGBitmapInfo) -> CGBitmapInfo = { CGBitmapInfo(arrayLiteral: $0, $1) }
    r.record("compiles", true)
}
