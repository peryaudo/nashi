// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImageComponentInfo_rawValue(_ r: Recorder) {
    let _: KeyPath<CGImageComponentInfo, UInt32> = \CGImageComponentInfo.rawValue
    r.record("compiles", true)
}
