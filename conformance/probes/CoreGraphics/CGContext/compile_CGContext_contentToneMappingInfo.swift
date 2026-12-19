// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGContext_compile_CGContext_contentToneMappingInfo(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let _: ReferenceWritableKeyPath<CGContext, CGContentToneMappingInfo> = \CGContext.contentToneMappingInfo
    }
    r.record("compiles", true)
}
