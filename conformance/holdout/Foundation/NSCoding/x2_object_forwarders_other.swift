// SPDX-License-Identifier: Apache-2.0
// X2: as the public probe x2_object_forwarders, in the reverse order and with an NSNumber.
import Foundation
import ProbeKit

final class NSC_x2_object_forwarders_other_Coder: NSCoder {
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

func probe_Foundation_NSCoding_x2_object_forwarders_other(_ r: Recorder) {
    let coder = NSC_x2_object_forwarders_other_Coder()
    let object = NSNumber(value: 3)
    coder.encodeByrefObject(object)
    coder.encodeBycopyObject(object)
    coder.encodeConditionalObject(object)
    coder.encodeRootObject(object)
    r.record("log", coder.log)
}
