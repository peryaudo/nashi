// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_create_type_abstract(_ r: Recorder) {
    let data = NSMutableData()
    r.record("created", CGImageDestinationCreateWithData(data as CFMutableData, "public.image" as CFString, 1, nil) != nil)
}
