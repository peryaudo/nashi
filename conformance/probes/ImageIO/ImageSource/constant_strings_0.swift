// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_constant_strings_0(_ r: Recorder) {
    r.record("kCGImageSourceTypeIdentifierHint", String(describing: kCGImageSourceTypeIdentifierHint))
    r.record("kCGImageSourceShouldAllowFloat", String(describing: kCGImageSourceShouldAllowFloat))
    r.record("kCGImageSourceShouldCache", String(describing: kCGImageSourceShouldCache))
    r.record("kCGImageSourceShouldCacheImmediately", String(describing: kCGImageSourceShouldCacheImmediately))
    r.record("kCGImageSourceCreateThumbnailFromImageIfAbsent", String(describing: kCGImageSourceCreateThumbnailFromImageIfAbsent))
    r.record("kCGImageSourceCreateThumbnailFromImageAlways", String(describing: kCGImageSourceCreateThumbnailFromImageAlways))
    r.record("kCGImageSourceThumbnailMaxPixelSize", String(describing: kCGImageSourceThumbnailMaxPixelSize))
    r.record("kCGImageSourceCreateThumbnailWithTransform", String(describing: kCGImageSourceCreateThumbnailWithTransform))
    r.record("kCGImageSourceSubsampleFactor", String(describing: kCGImageSourceSubsampleFactor))
    r.record("kCGImagePropertyFileContentsDictionary", String(describing: kCGImagePropertyFileContentsDictionary))
    r.record("kCGImagePropertyFileSize", String(describing: kCGImagePropertyFileSize))
    r.record("kCGImagePropertyImageCount", String(describing: kCGImagePropertyImageCount))
}
