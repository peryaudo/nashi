// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_beginPage_mediaBox(_ r: Recorder) {
    let _: (CGContext) -> (UnsafePointer<CGRect>?) -> Void = CGContext.beginPage(mediaBox:)
    r.record("compiles", true)
}
