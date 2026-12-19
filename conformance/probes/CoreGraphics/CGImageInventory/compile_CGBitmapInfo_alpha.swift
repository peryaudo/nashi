// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGBitmapInfo_alpha(_ r: Recorder) {
    let _: WritableKeyPath<CGBitmapInfo, CGImageAlphaInfo> = \CGBitmapInfo.alpha
    r.record("compiles", true)
}
