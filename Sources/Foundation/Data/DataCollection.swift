// SPDX-License-Identifier: Apache-2.0
// NSData as a collection of its bytes and as a DataProtocol, from
// https://developer.apple.com/documentation/foundation/nsdata and
// https://developer.apple.com/documentation/foundation/dataprotocol; that the positions count
// from 0 and that `regions` has one Data for each region of `enumerateBytes(_:)` are D15 and G13
// of docs/spec/Foundation/ValueClasses.md.

import FoundationEssentials

extension NSData: DataProtocol {
    /// D15: the first position is 0.
    @nonobjc
    public var startIndex: Int {
        0
    }

    @nonobjc
    public var endIndex: Int {
        length
    }

    @nonobjc
    public subscript(position: Int) -> UInt8 {
        guard position >= 0, position < length else {
            fatalError("NSData.subscript(_:): the position \(position) is outside the bytes, of which there are \(length)")
        }
        return bytes.load(fromByteOffset: position, as: UInt8.self)
    }

    /// Each region is read in place from the object's copy, which an immutable object is itself.
    @nonobjc
    public var regions: [Data] {
        let held = copy() as! NSData
        var regions: [Data] = []
        held.enumerateBytes { bytes, range, _ in
            regions.append(range.length == 0 ? Data() : Data(_referencing: bytes, count: range.length, owner: held))
        }
        return regions
    }
}
