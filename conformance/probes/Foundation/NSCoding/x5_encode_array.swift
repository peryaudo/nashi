// SPDX-License-Identifier: Apache-2.0
// X5: encodeArray(ofObjCType: "i", count: 3, at:) on a subclass that overrides
// encodeValue(ofObjCType:at:): the type codes logged.
import Foundation
import ProbeKit

final class NSC_x5_encode_array_Coder: NSCoder {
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

func probe_Foundation_NSCoding_x5_encode_array(_ r: Recorder) {
    let coder = NSC_x5_encode_array_Coder()
    let values: [Int32] = [1, 2, 3]
    coder.encodeArray(ofObjCType: "i", count: 3, at: values)
    r.record("log", coder.log)
}
