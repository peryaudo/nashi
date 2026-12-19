// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGBitmapInfo_insert(_ r: Recorder) {
    let _: (inout CGBitmapInfo, CGBitmapInfo) -> (inserted: Bool, memberAfterInsert: CGBitmapInfo) = { $0.insert($1) }
    r.record("compiles", true)
}
