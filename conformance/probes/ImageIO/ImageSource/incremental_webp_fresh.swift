// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, 48 x 32, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_incremental_webp_fresh(_ r: Recorder) {
    let data = Data(base64Encoded: "UklGRkgAAABXRUJQVlA4TDwAAAAvL8AHAB8gJCBj3TrZCQIBosOOXC+ehAIIVgj5/xCCmP+QthA3qGnbCCrJkjySb+bOEf2fgMbCzITGzAA=")!
    var observations: [[Any]] = []
    for length in 0...data.count {
        let source = CGImageSourceCreateIncremental(nil)
        CGImageSourceUpdateData(source, Data(data.prefix(length)) as CFData, false)
        observations.append([length, CGImageSourceGetType(source).map { String(describing: $0) } as Any, CGImageSourceGetCount(source), CGImageSourceGetStatus(source).rawValue, CGImageSourceGetStatusAtIndex(source, 0).rawValue, CGImageSourceCopyPropertiesAtIndex(source, 0, nil) != nil, CGImageSourceCreateImageAtIndex(source, 0, nil) != nil])
    }
    r.record("lengths", observations)
}
