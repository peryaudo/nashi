// SPDX-License-Identifier: Apache-2.0
// X4: as the public probe x4_encode_object_value, with an NSNumber and then nil.
import Foundation
import ProbeKit

final class NSC_x4_encode_object_value_other_Coder: NSCoder {
    var log: [String] = []
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        log.append("encodeValue(ofObjCType:at:) " + String(cString: type))
    }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {
        log.append("decodeValue(ofObjCType:at:) " + String(cString: type))
    }
}

func probe_Foundation_NSCoding_x4_encode_object_value_other(_ r: Recorder) {
    let coder = NSC_x4_encode_object_value_other_Coder()
    coder.encode(NSNumber(value: 1) as Any?)
    coder.encode(nil as Any?)
    r.record("log", coder.log)
}
