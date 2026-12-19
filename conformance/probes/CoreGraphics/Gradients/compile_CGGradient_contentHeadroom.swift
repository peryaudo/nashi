// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_compile_CGGradient_contentHeadroom(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let _: KeyPath<CGGradient, Float> = \CGGradient.contentHeadroom
    }
    r.record("compiles", true)
}
