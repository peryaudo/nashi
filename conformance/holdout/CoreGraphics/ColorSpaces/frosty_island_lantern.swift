// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ColorSpaces_frosty_island_lantern(_ r: Recorder) {
    var bytes: [UInt8] = []
    for index in 0..<1028 {
        let value: Int = index * 37 + 93
        bytes.append(UInt8(value % 256))
    }
    let candidate: CGColorSpace? = CGColorSpace(name: CGColorSpace.displayP3)
    guard let source = candidate else {
        r.record("baseAvailable", false)
        return
    }
    let result = bytes.withUnsafeBufferPointer {
        CGColorSpace(indexedBaseSpace: source, last: 2, colorTable: $0.baseAddress!)
    }
    guard let first = result else {
        r.record("accepted", false)
        return
    }
    func make(_ base: CGColorSpace, _ last: Int) -> CGColorSpace? {
        bytes.withUnsafeBufferPointer {
            CGColorSpace(indexedBaseSpace: base, last: last, colorTable: $0.baseAddress!)
        }
    }
    let same = make(source, 2)
    let shorter = make(source, 1)
    let otherBase = make(CGColorSpaceCreateDeviceRGB(), 2)
    bytes[8] ^= 1
    let changed = make(source, 2)
    r.record("sameEqual", first == same)
    r.record("sameIdentical", first === same)
    r.record("sameHash", first.hashValue == same?.hashValue)
    r.record("shorterEqual", first == shorter)
    r.record("differentBaseEqual", first == otherBase)
    r.record("changedEqual", first == changed)
    r.record("baseEqual", first == source)
}
