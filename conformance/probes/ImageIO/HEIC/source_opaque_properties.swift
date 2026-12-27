// SPDX-License-Identifier: Apache-2.0
// HEIC made on Linux by libheif 1.17.6 and its x265 encoder from the pixels named here:
// 64 x 48, quadrants of RGB (200,40,40), (40,160,60), (50,70,200), (220,200,30), row by row;
// 8 bits, opaque, lossy quality 95, 4:2:0, NCLX 1/13/6 full range.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_HEIC_source_opaque_properties(_ r: Recorder) {
    let data = Data(base64Encoded: "AAAAHGZ0eXBoZWljAAAAAG1pZjFoZWljbWlhZgAAAX1tZXRhAAAAAAAAACFoZGxyAAAAAAAAAABwaWN0AAAAAAAAAAAAAAAAAAAAAA5waXRtAAAAAAABAAAAImlsb2MAAAAAREAAAQABAAAAAAGhAAEAAAAAAAABAQAAACNpaW5mAAAAAAABAAAAFWluZmUCAAAAAAEAAGh2YzEAAAAA/WlwcnAAAADdaXBjbwAAAHZodmNDAQNwAAAAAAAAAAAAHvAA/P34+AAADwMgAAEAGEABDAH//wNwAAADAJAAAAMAAAMAHroCQCEAAQAqQgEBA3AAAAMAkAAAAwAAAwAeoCCBBZbq5Ka5uAhoMCAAAAMAIAAAAwAhIgABAAZEAcFzwIkAAAAUaXNwZQAAAAAAAABAAAAAQAAAAChjbGFwAAAAQAAAAAEAAAAwAAAAAQAAAAAAAAAC////8AAAAAIAAAATY29scm5jbHgAAQANAAaAAAAAEHBpeGkAAAAAAwgICAAAABhpcG1hAAAAAAAAAAEAAQWBAoMEBQAAAQltZGF0AAAA/SgBrwa4ZBIz/nz///8kV+h/QoB26jT7yFjs367/ffia3//qK+oB+Hcm6FlhG/gqxP7TesuzV/msjWNI/f+SYAqMoc6nKD02NgJWn3E7M92Av/TMf/42dASJ+n/DP/8dS8i77+4P/vD1z5BwE97GC/msvxqJF+953Z8fWq4e5AsgG3yMbS8svIN0yajMLYhcFrvkJP2vu1oGhVFoDhtCWhHVO5AHJ+F/flS6ftXuszF4651dkk+E6shJI1UzlzhGQYSLXjV3D6nmZl52EIPQ4MM2P/JK5nAKdAGI2kCnHOqi7y7DCTHmL+7p3fLApvPv+Sstfo/R8fWu3/lDA8c=")!
    func properties(_ source: CGImageSource, _ index: Int, _ label: String) {
        let found = (CGImageSourceCopyPropertiesAtIndex(source, index, nil) as NSDictionary?) as? [String: Any]
        r.record(label + "_present", found != nil)
        let values = found ?? [:]
        r.record(label + "_width", (values[kCGImagePropertyPixelWidth as String] as? NSNumber)?.intValue)
        r.record(label + "_height", (values[kCGImagePropertyPixelHeight as String] as? NSNumber)?.intValue)
        r.record(label + "_depth", (values[kCGImagePropertyDepth as String] as? NSNumber)?.intValue)
        r.record(label + "_model", values[kCGImagePropertyColorModel as String] as? String)
        r.record(label + "_alpha", (values[kCGImagePropertyHasAlpha as String] as? NSNumber)?.boolValue)
        r.record(label + "_orientation", (values[kCGImagePropertyOrientation as String] as? NSNumber)?.intValue)
        r.record(label + "_profile", values[kCGImagePropertyProfileName as String] as? String)
        r.record(label + "_namedSpace", values[kCGImagePropertyNamedColorSpace as String] as? String)
        r.record(label + "_primary", (values[kCGImagePropertyPrimaryImage as String] as? NSNumber)?.intValue)
    }
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
        r.record("created", false)
        return
    }
    r.record("created", true)
    r.record("type", CGImageSourceGetType(source).map { $0 as String })
    r.record("count", CGImageSourceGetCount(source))
    r.record("primaryIndex", CGImageSourceGetPrimaryImageIndex(source))
    properties(source, 0, "image")
}
