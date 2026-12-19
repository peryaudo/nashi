// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_type_CGImageComponentInfo(_ r: Recorder) {
    let _: CGImageComponentInfo.Type = CGImageComponentInfo.self
    r.record("compiles", true)
}
