// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImageComponentInfo_init_rawValue(_ r: Recorder) {
    let _: (UInt32) -> CGImageComponentInfo? = { CGImageComponentInfo(rawValue: $0) }
    r.record("compiles", true)
}
