// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGBitmapInfo_component(_ r: Recorder) {
    let _: WritableKeyPath<CGBitmapInfo, CGImageComponentInfo> = \CGBitmapInfo.component
    r.record("compiles", true)
}
