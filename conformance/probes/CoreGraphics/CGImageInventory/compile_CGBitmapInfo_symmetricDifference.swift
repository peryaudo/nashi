// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGBitmapInfo_symmetricDifference(_ r: Recorder) {
    let _: (CGBitmapInfo, CGBitmapInfo) -> CGBitmapInfo = { $0.symmetricDifference($1) }
    r.record("compiles", true)
}
