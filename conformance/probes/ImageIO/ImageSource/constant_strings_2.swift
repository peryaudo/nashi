// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_constant_strings_2(_ r: Recorder) {
    r.record("kCGImagePropertyHasAlpha", String(describing: kCGImagePropertyHasAlpha))
    r.record("kCGImagePropertyNamedColorSpace", String(describing: kCGImagePropertyNamedColorSpace))
    r.record("kCGImagePropertyProfileName", String(describing: kCGImagePropertyProfileName))
    r.record("kCGImagePropertyColorModel", String(describing: kCGImagePropertyColorModel))
    r.record("kCGImagePropertyColorModelRGB", String(describing: kCGImagePropertyColorModelRGB))
    r.record("kCGImagePropertyColorModelCMYK", String(describing: kCGImagePropertyColorModelCMYK))
    r.record("kCGImagePropertyColorModelGray", String(describing: kCGImagePropertyColorModelGray))
    r.record("kCGImagePropertyColorModelLab", String(describing: kCGImagePropertyColorModelLab))
    r.record("kCGImagePropertyHeight", String(describing: kCGImagePropertyHeight))
    r.record("kCGImagePropertyWidth", String(describing: kCGImagePropertyWidth))
    r.record("kCGImagePropertyBytesPerRow", String(describing: kCGImagePropertyBytesPerRow))
    r.record("kCGImagePropertyGIFDictionary", String(describing: kCGImagePropertyGIFDictionary))
}
