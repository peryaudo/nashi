// SPDX-License-Identifier: Apache-2.0
// X8: version(forClassName:) on recording_coder. May end the process.
// Holdout twin: other inputs.
import Foundation
import ProbeKit

final class NSC_x8_version_recording_coder_other_Coder: NSCoder {
    override func encode(_ object: Any?) {}
    override func encode(_ object: Any?, forKey key: String) {}
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at addr: UnsafeRawPointer) {}
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at data: UnsafeMutableRawPointer) {}
}

func probe_Foundation_NSCoding_x8_version_recording_coder_other(_ r: Recorder) {
    let c = NSC_x8_version_recording_coder_other_Coder()
    let known = c.version(forClassName: "NSNumber")
    r.record("known", known)
    r.record("known_is_notfound", known == NSNotFound)
    let unknown = c.version(forClassName: "probe.NoSuchClassX")
    r.record("unknown", unknown)
    r.record("unknown_is_notfound", unknown == NSNotFound)
}
