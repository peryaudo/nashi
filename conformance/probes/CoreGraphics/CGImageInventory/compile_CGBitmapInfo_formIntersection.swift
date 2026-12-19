// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGBitmapInfo_formIntersection(_ r: Recorder) {
    let _: (inout CGBitmapInfo, CGBitmapInfo) -> Void = { $0.formIntersection($1) }
    r.record("compiles", true)
}
