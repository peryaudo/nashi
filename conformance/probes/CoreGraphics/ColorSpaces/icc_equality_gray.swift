// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_icc_equality_gray(_ r: Recorder) {
    guard let source = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2), let profile = source.copyICCData() as Data? else {
        r.record("available", false)
        return
    }
    guard let other = CGColorSpace(name: CGColorSpace.linearGray), let otherData = other.copyICCData(),
          let first = CGColorSpace(iccData: profile as CFData),
          let second = CGColorSpace(iccData: profile as CFData),
          let different = CGColorSpace(iccData: otherData) else {
        r.record("created", false)
        return
    }
    r.record("sameBytesEqual", first == second)
    r.record("sameBytesIdentical", first === second)
    r.record("sameBytesHash", first.hashValue == second.hashValue)
    r.record("differentBytesEqual", first == different)
}
