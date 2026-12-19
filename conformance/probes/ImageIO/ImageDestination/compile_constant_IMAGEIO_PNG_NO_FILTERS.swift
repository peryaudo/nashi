// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_compile_constant_IMAGEIO_PNG_NO_FILTERS(_ r: Recorder) {
    let _: Int32 = IMAGEIO_PNG_NO_FILTERS
    r.record("compiled", true)
}
