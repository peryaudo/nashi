// SPDX-License-Identifier: Apache-2.0
// X7: as the public probe x7_system_version, with a subclass that also overrides
// allowsKeyedCoding to true: the NSCoder default of systemVersion. May end the process.
import Foundation
import ProbeKit

final class NSC_x7_system_version_other_Coder: NSCoder {
    var log: [String] = []
    override var allowsKeyedCoding: Bool { true }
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

func probe_Foundation_NSCoding_x7_system_version_other(_ r: Recorder) {
    let coder = NSC_x7_system_version_other_Coder()
    r.record("value", coder.systemVersion)
}
