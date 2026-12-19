// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_constant_strings_6(_ r: Recorder) {
    r.record("kCGImagePropertyPNGComment", String(describing: kCGImagePropertyPNGComment))
    r.record("kCGImagePropertyPNGDisclaimer", String(describing: kCGImagePropertyPNGDisclaimer))
    r.record("kCGImagePropertyPNGWarning", String(describing: kCGImagePropertyPNGWarning))
    r.record("kCGImagePropertyPNGAuthor", String(describing: kCGImagePropertyPNGAuthor))
    r.record("kCGImagePropertyPNGCopyright", String(describing: kCGImagePropertyPNGCopyright))
    r.record("kCGImagePropertyPNGCreationTime", String(describing: kCGImagePropertyPNGCreationTime))
    r.record("kCGImagePropertyPNGModificationTime", String(describing: kCGImagePropertyPNGModificationTime))
    r.record("kCGImagePropertyPNGSoftware", String(describing: kCGImagePropertyPNGSoftware))
    r.record("kCGImagePropertyImageIndex", String(describing: kCGImagePropertyImageIndex))
    r.record("kCGImagePropertyPNGPixelsAspectRatio", String(describing: kCGImagePropertyPNGPixelsAspectRatio))
    r.record("kCGImagePropertyPNGTransparency", String(describing: kCGImagePropertyPNGTransparency))
    r.record("kCGImagePropertyTIFFDictionary", String(describing: kCGImagePropertyTIFFDictionary))
}
