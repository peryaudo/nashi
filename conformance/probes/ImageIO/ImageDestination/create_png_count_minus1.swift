// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_create_png_count_minus1(_ r: Recorder) {
    let data = NSMutableData()
    r.record("created", CGImageDestinationCreateWithData(data as CFMutableData, "public.png" as CFString, -1, nil) != nil)
}
