// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_addDocumentMetadata(_ r: Recorder) {
    let _: (CGContext) -> (CFData?) -> Void = CGContext.addDocumentMetadata(_:)
    r.record("compiles", true)
}
