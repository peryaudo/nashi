// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_frosty_brook_lantern(_ r: Recorder) {
    guard let source = CGColorSpace(name: CGColorSpace.displayP3), let profile = source.copyICCData() as Data? else {
        r.record("available", false)
        return
    }
    let mutable = NSMutableData(data: profile)
    guard let result = CGColorSpace(iccData: mutable) else {
        r.record("accepted", false)
        return
    }
    let before = (result.copyICCData() as Data?).map { Data(Array($0)) }
    mutable.resetBytes(in: NSRange(location: 0, length: mutable.length))
    r.record("profileUnchanged", before == (result.copyICCData() as Data?))
}
