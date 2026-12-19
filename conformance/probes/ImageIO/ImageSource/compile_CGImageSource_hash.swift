// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSource.hash(into:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSource_hash(_ r: Recorder) {
    let _: (CGImageSource, inout Hasher) -> Void = { $0.hash(into: &$1) }
    r.record("compiled", true)
}
