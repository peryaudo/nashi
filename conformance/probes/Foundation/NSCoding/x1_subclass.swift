// SPDX-License-Identifier: Apache-2.0
// X1: allowsKeyedCoding of a subclass of NSCoder that does not override it.
import Foundation
import ProbeKit

final class NSC_x1_subclass_Coder: NSCoder {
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

func probe_Foundation_NSCoding_x1_subclass(_ r: Recorder) {
    let coder = NSC_x1_subclass_Coder()
    r.record("allows_keyed_coding", coder.allowsKeyedCoding)
}
