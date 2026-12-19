// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_supported_identifiers(_ r: Recorder) {
    let identifiers = CGImageSourceCopyTypeIdentifiers()
    let values = identifiers as NSArray as! [String]
    r.record("ordered", values)
    r.record("sorted", values.sorted())
    r.record("unique", Set(values).count == values.count)
    r.record("repeat", values == (CGImageSourceCopyTypeIdentifiers() as NSArray as! [String]))
    for value in ["public.png", "public.jpeg", "com.compuserve.gif", "org.webmproject.webp"] {
        r.record(value, values.contains(value))
    }
}
