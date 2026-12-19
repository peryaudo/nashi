// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceUpdateData(_:_:_:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceUpdateData(_ r: Recorder) {
    let _: (CGImageSource, CFData, Bool) -> Void = CGImageSourceUpdateData(_:_:_:)
    r.record("compiled", true)
}
