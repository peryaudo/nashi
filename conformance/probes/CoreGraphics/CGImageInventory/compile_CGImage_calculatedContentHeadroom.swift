// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImage_calculatedContentHeadroom(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let _: KeyPath<CGImage, Float> = \CGImage.calculatedContentHeadroom
    }
    r.record("compiles", true)
}
