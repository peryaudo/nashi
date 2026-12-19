// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImageComponentInfo_integer(_ r: Recorder) {
    let _: CGImageComponentInfo = CGImageComponentInfo.integer
    r.record("compiles", true)
}
