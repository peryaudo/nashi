// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_cf_roundtrip(_ r: Recorder) {
    let data = Data([UInt8(2), 7, 19])
    let a = data as CFData
    let b = NSData(data: data) as CFData
    r.record("bytes", Array(a as Data))
    r.record("equal", a == b)
    r.record("hashEqual", a.hashValue == b.hashValue)
    let url = URL(string: "https://example.invalid/a")!
    let cf = url as CFURL
    r.record("url", (cf as URL).absoluteString)
}
