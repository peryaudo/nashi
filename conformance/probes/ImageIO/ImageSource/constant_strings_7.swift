// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_constant_strings_7(_ r: Recorder) {
    r.record("kCGImagePropertyTIFFOrientation", String(describing: kCGImagePropertyTIFFOrientation))
    r.record("kCGImagePropertyTIFFXResolution", String(describing: kCGImagePropertyTIFFXResolution))
    r.record("kCGImagePropertyTIFFYResolution", String(describing: kCGImagePropertyTIFFYResolution))
    r.record("kCGImagePropertyTIFFResolutionUnit", String(describing: kCGImagePropertyTIFFResolutionUnit))
    r.record("kCGImagePropertyExifDictionary", String(describing: kCGImagePropertyExifDictionary))
    r.record("kCGImagePropertyExifColorSpace", String(describing: kCGImagePropertyExifColorSpace))
    r.record("kCGImagePropertyExifPixelXDimension", String(describing: kCGImagePropertyExifPixelXDimension))
    r.record("kCGImagePropertyExifPixelYDimension", String(describing: kCGImagePropertyExifPixelYDimension))
}
