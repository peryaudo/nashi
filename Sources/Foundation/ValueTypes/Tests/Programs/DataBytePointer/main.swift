// SPDX-License-Identifier: Apache-2.0
import CoreFoundation
import Foundation

var freed = 0

/// Takes the pointer of a part of a larger buffer and lets both go.
func read(_ part: (Data) -> Data) {
    let storage = UnsafeMutableRawPointer.allocate(byteCount: 4096, alignment: 8)
    for index in 0..<4096 { storage.storeBytes(of: UInt8(truncatingIfNeeded: index), toByteOffset: index, as: UInt8.self) }
    let whole = Data(bytesNoCopy: storage, count: 4096, deallocator: .custom { pointer, _ in
        pointer.deallocate()
        freed += 1
    })
    let value = part(whole)
    let object = value as CFData
    let pointer = CFDataGetBytePtr(object)!
    precondition(Array(UnsafeBufferPointer(start: pointer, count: value.count)) == Array(value))
    withExtendedLifetime(object) {}
}

read { $0[5..<9] }
precondition(freed == 1)
read { $0.suffix(MemoryLayout<Data>.size) }
precondition(freed == 2)
print("checks: 2")
