// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImageComponentInfo_float(_ r: Recorder) {
    let _: CGImageComponentInfo = CGImageComponentInfo.float
    r.record("compiles", true)
}
