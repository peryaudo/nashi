// SPDX-License-Identifier: Apache-2.0
// NSUUID(coder:) with a non-keyed coder whose keyed byte read yields 16 bytes.
import Foundation
import ProbeKit

private final class PlainBytesCoder: NSCoder {
    override var allowsKeyedCoding: Bool { false }
    override func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? {
        lengthp?.pointee = 16
        return UnsafePointer(PlainBytesCoder.storage)
    }
    nonisolated(unsafe) static let storage: UnsafeMutablePointer<UInt8> = {
        let p = UnsafeMutablePointer<UInt8>.allocate(capacity: 16)
        for i in 0..<16 { p[i] = UInt8(i + 1) }
        return p
    }()
}

func probe_Foundation_UUID_ns_init_coder_non_keyed_bytes(_ r: Recorder) {
    let c = PlainBytesCoder()
    let o = NSUUID(coder: c)
    r.record("made", o != nil)
    r.record("bytes", o.map { withUnsafeBytes(of: ($0 as UUID).uuid) { $0.map { Int($0) } } })
}
