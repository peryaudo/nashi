// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGBitmapInfo_init_sequence(_ r: Recorder) {
    let _: ([CGBitmapInfo]) -> CGBitmapInfo = { CGBitmapInfo($0) }
    r.record("compiles", true)
}
