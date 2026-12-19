// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_constant_IMAGEIO_PNG_FILTER_UP(_ r: Recorder) {
    let _: Int32 = IMAGEIO_PNG_FILTER_UP
    r.record("compiled", true)
}
