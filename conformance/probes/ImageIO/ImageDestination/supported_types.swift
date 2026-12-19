// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageDestination_supported_types(_ r: Recorder) {
    let types = CGImageDestinationCopyTypeIdentifiers() as NSArray
    let list = types.compactMap { $0 as? String }
    let other = (CGImageSourceCopyTypeIdentifiers() as NSArray).compactMap { $0 as? String }
    r.record("ordered", list)
    r.record("sorted", list.sorted())
    r.record("png", list.contains("public.png"))
    r.record("jpeg", list.contains("public.jpeg"))
    r.record("duplicates", Set(list).count != list.count)
    r.record("repeat", types == (CGImageDestinationCopyTypeIdentifiers() as NSArray))
    r.record("writeOnly", list.filter { !other.contains($0) })
}
