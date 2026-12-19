// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGBitmapInfo_isSuperset(_ r: Recorder) {
    let _: (CGBitmapInfo, CGBitmapInfo) -> Bool = { $0.isSuperset(of: $1) }
    r.record("compiles", true)
}
