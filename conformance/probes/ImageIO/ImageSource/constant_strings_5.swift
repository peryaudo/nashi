// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_constant_strings_5(_ r: Recorder) {
    r.record("kCGImagePropertyPNGXPixelsPerMeter", String(describing: kCGImagePropertyPNGXPixelsPerMeter))
    r.record("kCGImagePropertyPNGYPixelsPerMeter", String(describing: kCGImagePropertyPNGYPixelsPerMeter))
    r.record("kCGImagePropertyPNGGamma", String(describing: kCGImagePropertyPNGGamma))
    r.record("kCGImagePropertyPNGInterlaceType", String(describing: kCGImagePropertyPNGInterlaceType))
    r.record("kCGImagePropertyPNGsRGBIntent", String(describing: kCGImagePropertyPNGsRGBIntent))
    r.record("kCGImagePropertyPNGChromaticities", String(describing: kCGImagePropertyPNGChromaticities))
    r.record("kCGImagePropertyAPNGFrameInfoArray", String(describing: kCGImagePropertyAPNGFrameInfoArray))
    r.record("kCGImagePropertyAPNGDelayTime", String(describing: kCGImagePropertyAPNGDelayTime))
    r.record("kCGImagePropertyAPNGUnclampedDelayTime", String(describing: kCGImagePropertyAPNGUnclampedDelayTime))
    r.record("kCGImagePropertyAPNGLoopCount", String(describing: kCGImagePropertyAPNGLoopCount))
    r.record("kCGImagePropertyPNGTitle", String(describing: kCGImagePropertyPNGTitle))
    r.record("kCGImagePropertyPNGDescription", String(describing: kCGImagePropertyPNGDescription))
}
