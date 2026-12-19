// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_constant_strings_1(_ r: Recorder) {
    r.record("kCGImagePropertyIsIndexed", String(describing: kCGImagePropertyIsIndexed))
    r.record("kCGImagePropertyImages", String(describing: kCGImagePropertyImages))
    r.record("kCGImagePropertyThumbnailImages", String(describing: kCGImagePropertyThumbnailImages))
    r.record("kCGImagePropertyPrimaryImage", String(describing: kCGImagePropertyPrimaryImage))
    r.record("kCGImagePropertyIsFloat", String(describing: kCGImagePropertyIsFloat))
    r.record("kCGImagePropertyOrientation", String(describing: kCGImagePropertyOrientation))
    r.record("kCGImagePropertyPixelFormat", String(describing: kCGImagePropertyPixelFormat))
    r.record("kCGImagePropertyPixelWidth", String(describing: kCGImagePropertyPixelWidth))
    r.record("kCGImagePropertyPixelHeight", String(describing: kCGImagePropertyPixelHeight))
    r.record("kCGImagePropertyDPIHeight", String(describing: kCGImagePropertyDPIHeight))
    r.record("kCGImagePropertyDPIWidth", String(describing: kCGImagePropertyDPIWidth))
    r.record("kCGImagePropertyDepth", String(describing: kCGImagePropertyDepth))
}
