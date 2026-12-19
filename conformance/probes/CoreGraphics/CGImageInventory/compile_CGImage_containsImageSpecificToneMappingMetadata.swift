// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImage_containsImageSpecificToneMappingMetadata(_ r: Recorder) {
    if #available(iOS 18.0, macOS 15.0, *) {
        let _: KeyPath<CGImage, Bool> = \CGImage.containsImageSpecificToneMappingMetadata
    }
    r.record("compiles", true)
}
