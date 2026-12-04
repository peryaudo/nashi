// SPDX-License-Identifier: Apache-2.0
// X7: the NSCoder default of allowedClasses (nil or not) on a subclass that overrides only the
// four coding methods. May end the process.
import Foundation
import ProbeKit

final class NSC_x7_allowed_classes_Coder: NSCoder {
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

func probe_Foundation_NSCoding_x7_allowed_classes(_ r: Recorder) {
    let coder = NSC_x7_allowed_classes_Coder()
    r.record("value", coder.allowedClasses == nil)
}
