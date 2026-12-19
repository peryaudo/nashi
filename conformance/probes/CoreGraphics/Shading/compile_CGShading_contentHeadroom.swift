// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_CGShading_contentHeadroom(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let _: KeyPath<CGShading, Float> = \CGShading.contentHeadroom
    }
    r.record("compiles", true)
}
