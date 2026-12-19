// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_constant_strings_4(_ r: Recorder) {
    r.record("kCGImagePropertyJFIFIsProgressive", String(describing: kCGImagePropertyJFIFIsProgressive))
    r.record("kCGImagePropertyJFIFVersion", String(describing: kCGImagePropertyJFIFVersion))
    r.record("kCGImagePropertyWebPDictionary", String(describing: kCGImagePropertyWebPDictionary))
    r.record("kCGImagePropertyWebPCanvasPixelHeight", String(describing: kCGImagePropertyWebPCanvasPixelHeight))
    r.record("kCGImagePropertyWebPCanvasPixelWidth", String(describing: kCGImagePropertyWebPCanvasPixelWidth))
    r.record("kCGImagePropertyWebPFrameInfoArray", String(describing: kCGImagePropertyWebPFrameInfoArray))
    r.record("kCGImagePropertyWebPDelayTime", String(describing: kCGImagePropertyWebPDelayTime))
    r.record("kCGImagePropertyWebPUnclampedDelayTime", String(describing: kCGImagePropertyWebPUnclampedDelayTime))
    r.record("kCGImagePropertyWebPLoopCount", String(describing: kCGImagePropertyWebPLoopCount))
    r.record("kCGImagePropertyPNGDictionary", String(describing: kCGImagePropertyPNGDictionary))
    r.record("kCGImagePropertyAPNGCanvasPixelHeight", String(describing: kCGImagePropertyAPNGCanvasPixelHeight))
    r.record("kCGImagePropertyAPNGCanvasPixelWidth", String(describing: kCGImagePropertyAPNGCanvasPixelWidth))
}
