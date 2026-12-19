// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, 48 x 32, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35).
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import func CoreFoundation.CFDataGetLength
import func CoreFoundation.CFDataGetBytePtr
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_source_identity(_ r: Recorder) {
    let data = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAADAAAAAgCAIAAADbtmxLAAAAWklEQVR4nO3QoRGAMAAEwSQ1YND0QmwUgq5SGAZNMSnhzAvEbQE/N1/f4ywJ19wiOy2yEmQQMYgYRAwiBhGDiEGk7uOLDD13j+z87iGDiEHEIGIQMYgYRAwiCyMVBSi0YTftAAAAAElFTkSuQmCC")!
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    let other = CGImageSourceCreateWithData(data as CFData, nil)!
    r.record("self", source == source)
    r.record("other", source == other)
    r.record("sameHash", source.hashValue == source.hashValue)
    r.record("typeMatches", CFGetTypeID(source) == CGImageSourceGetTypeID())
    r.record("typeDiffers", CFGetTypeID(source) != CFGetTypeID(data as CFData))
    let first = CGImageSourceCreateImageAtIndex(source, 0, nil)
    let second = CGImageSourceCreateImageAtIndex(source, 0, nil)
    r.record("sameImage", first == second)
}
