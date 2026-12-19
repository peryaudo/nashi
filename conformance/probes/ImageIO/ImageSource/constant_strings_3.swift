// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_constant_strings_3(_ r: Recorder) {
    r.record("kCGImagePropertyGIFCanvasPixelHeight", String(describing: kCGImagePropertyGIFCanvasPixelHeight))
    r.record("kCGImagePropertyGIFCanvasPixelWidth", String(describing: kCGImagePropertyGIFCanvasPixelWidth))
    r.record("kCGImagePropertyGIFHasGlobalColorMap", String(describing: kCGImagePropertyGIFHasGlobalColorMap))
    r.record("kCGImagePropertyGIFImageColorMap", String(describing: kCGImagePropertyGIFImageColorMap))
    r.record("kCGImagePropertyGIFFrameInfoArray", String(describing: kCGImagePropertyGIFFrameInfoArray))
    r.record("kCGImagePropertyGIFDelayTime", String(describing: kCGImagePropertyGIFDelayTime))
    r.record("kCGImagePropertyGIFUnclampedDelayTime", String(describing: kCGImagePropertyGIFUnclampedDelayTime))
    r.record("kCGImagePropertyGIFLoopCount", String(describing: kCGImagePropertyGIFLoopCount))
    r.record("kCGImagePropertyJFIFDictionary", String(describing: kCGImagePropertyJFIFDictionary))
    r.record("kCGImagePropertyJFIFXDensity", String(describing: kCGImagePropertyJFIFXDensity))
    r.record("kCGImagePropertyJFIFYDensity", String(describing: kCGImagePropertyJFIFYDensity))
    r.record("kCGImagePropertyJFIFDensityUnit", String(describing: kCGImagePropertyJFIFDensityUnit))
}
