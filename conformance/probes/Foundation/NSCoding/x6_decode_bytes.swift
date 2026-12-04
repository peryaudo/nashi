// SPDX-License-Identifier: Apache-2.0
// X6: decodeBytes(withReturnedLength:) on a subclass whose decodeValue(ofObjCType:at:) logs the
// type code, writes the length 3 for the type code "I" and the bytes [7, 8, 9] for "[3c]", and
// writes nothing for any other type code: the log, the length, and the bytes it wrote.
import Foundation
import ProbeKit

final class NSC_x6_decode_bytes_Coder: NSCoder {
    var log: [String] = []
    var wroteBytes = false
    override func encode(_ object: Any?) {
        log.append("encode(_:)")
    }
    override func encode(_ object: Any?, forKey key: String) {
        log.append("encode(_:forKey:) " + key)
    }
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        log.append("encodeValue(ofObjCType:at:) " + String(cString: type))
    }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {
        let code = String(cString: type)
        log.append("decodeValue(ofObjCType:at:) " + code)
        if code == "I" {
            data.storeBytes(of: UInt32(3), as: UInt32.self)
        } else if code == "[3c]" {
            data.copyMemory(from: [UInt8(7), 8, 9], byteCount: 3)
            wroteBytes = true
        }
    }
}

func probe_Foundation_NSCoding_x6_decode_bytes(_ r: Recorder) {
    let coder = NSC_x6_decode_bytes_Coder()
    var length = -1
    let pointer = coder.decodeBytes(withReturnedLength: &length)
    r.record("log", coder.log)
    r.record("length", length)
    r.record("pointer_is_nil", pointer == nil)
    if coder.wroteBytes, let pointer = pointer, length == 3 {
        r.record("bytes", Array(UnsafeMutableBufferPointer(start: pointer.assumingMemoryBound(to: UInt8.self), count: 3)).map { Int($0) })
    } else {
        r.record("bytes", nil as [Int]?)
    }
}
