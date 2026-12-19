// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_init_consumer_mediaBox(_ r: Recorder) {
    let _: (CGDataConsumer, UnsafePointer<CGRect>?, CFDictionary?) -> CGContext? = CGContext.init(consumer:mediaBox:_:)
    r.record("compiles", true)
}
