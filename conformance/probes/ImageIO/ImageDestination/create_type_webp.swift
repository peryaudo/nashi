// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_create_type_webp(_ r: Recorder) {
    let data = NSMutableData()
    r.record("created", CGImageDestinationCreateWithData(data as CFMutableData, "org.webmproject.webp" as CFString, 1, nil) != nil)
}
