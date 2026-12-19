// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 56 x 40.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_dahlia_spruce_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "UklGRkgAAABXRUJQVlA4TDwAAAAvN8AJAB8gJCBj3TrZCQIBosOOXC+ehAIIVgj5/xCCmP+QthA3KGrbBirJkhzJMwD6jOj/BDQXJ0FsTgI=")!
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, data as CFData, false)
    r.record("before", CGImageSourceGetStatus(source).rawValue)
    CGImageSourceUpdateData(source, data as CFData, true)
    r.record("after", CGImageSourceGetStatus(source).rawValue)
}
