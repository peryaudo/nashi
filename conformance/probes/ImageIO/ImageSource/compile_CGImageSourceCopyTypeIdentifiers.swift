// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceCopyTypeIdentifiers().
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceCopyTypeIdentifiers(_ r: Recorder) {
    let _: () -> CFArray = CGImageSourceCopyTypeIdentifiers()
    r.record("compiled", true)
}
