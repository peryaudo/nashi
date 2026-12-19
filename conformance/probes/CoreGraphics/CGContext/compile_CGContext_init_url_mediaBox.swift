// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_init_url_mediaBox(_ r: Recorder) {
    let _: (CFURL, UnsafePointer<CGRect>?, CFDictionary?) -> CGContext? = CGContext.init(_:mediaBox:_:)
    r.record("compiles", true)
}
