// SPDX-License-Identifier: Apache-2.0
// X6: decodeBytes(withReturnedLength:) on a subclass whose decodeValue(ofObjCType:at:) writes
// nothing and logs the type code: the log.
import Foundation
import ProbeKit

final class NSC_x6_decode_bytes_Coder: NSCoder {
    var log: [String] = []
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
        log.append("decodeValue(ofObjCType:at:) " + String(cString: type))
    }
}

func probe_Foundation_NSCoding_x6_decode_bytes(_ r: Recorder) {
    let coder = NSC_x6_decode_bytes_Coder()
    var length = -1
    let pointer = coder.decodeBytes(withReturnedLength: &length)
    r.record("log", coder.log)
    r.record("pointer_is_nil", pointer == nil)
}
