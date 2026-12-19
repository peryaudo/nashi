// SPDX-License-Identifier: Apache-2.0
import Foundation
import func CoreFoundation.CFGetTypeID
import func CoreFoundation.CFBooleanGetTypeID
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_identity(_ r: Recorder) {
    let data = NSMutableData()
    guard let a = CGImageDestinationCreateWithData(data as CFMutableData, "public.png" as CFString, 1, nil),
          let b = CGImageDestinationCreateWithData(data as CFMutableData, "public.png" as CFString, 1, nil) else { r.record("created", false); return }
    r.record("same", a == a)
    r.record("distinct", a == b)
    var hasher = Hasher(); a.hash(into: &hasher)
    r.record("hash", a.hashValue == a.hashValue)
    r.record("hashInto", hasher.finalize() == a.hashValue)
    r.record("typeID", CFGetTypeID(a) == CGImageDestinationGetTypeID())
    r.record("sourceID", CGImageDestinationGetTypeID() == CGImageSourceGetTypeID())
}
