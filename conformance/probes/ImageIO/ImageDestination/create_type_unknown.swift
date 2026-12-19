// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_create_type_unknown(_ r: Recorder) {
    let data = NSMutableData()
    r.record("created", CGImageDestinationCreateWithData(data as CFMutableData, "invalid.example" as CFString, 1, nil) != nil)
}
