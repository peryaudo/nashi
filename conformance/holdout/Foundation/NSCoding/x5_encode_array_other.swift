// SPDX-License-Identifier: Apache-2.0
// X5: as the public probe x5_encode_array, with encodeArray(ofObjCType: "d", count: 2, at:).
import Foundation
import ProbeKit

final class NSC_x5_encode_array_other_Coder: NSCoder {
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

func probe_Foundation_NSCoding_x5_encode_array_other(_ r: Recorder) {
    let coder = NSC_x5_encode_array_other_Coder()
    let values: [Double] = [1.5, 2.5]
    coder.encodeArray(ofObjCType: "d", count: 2, at: values)
    r.record("log", coder.log)
}
