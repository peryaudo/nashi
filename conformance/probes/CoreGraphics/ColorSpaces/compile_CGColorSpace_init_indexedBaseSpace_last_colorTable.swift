// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_compile_CGColorSpace_init_indexedBaseSpace_last_colorTable(_ r: Recorder) {
    let _: (CGColorSpace, Int, UnsafePointer<UInt8>) -> CGColorSpace? = CGColorSpace.init(indexedBaseSpace:last:colorTable:)
    r.record("compiled", true)
}
