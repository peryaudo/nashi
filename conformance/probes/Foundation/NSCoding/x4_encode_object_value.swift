// SPDX-License-Identifier: Apache-2.0
// X4: encode(_:) with an object on a subclass that does not override encode(_:): the log of
// encodeValue(ofObjCType:at:).
import Foundation
import ProbeKit

final class NSC_x4_encode_object_value_Coder: NSCoder {
    var log: [String] = []
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {
        log.append("encodeValue(ofObjCType:at:) " + String(cString: type))
    }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {
        log.append("decodeValue(ofObjCType:at:) " + String(cString: type))
    }
}

func probe_Foundation_NSCoding_x4_encode_object_value(_ r: Recorder) {
    let coder = NSC_x4_encode_object_value_Coder()
    coder.encode(NSString(string: "x") as Any?)
    r.record("log", coder.log)
}
