// SPDX-License-Identifier: Apache-2.0
// F10: as the public probe f10_archiver_before_fail, on an archiver that does not require secure coding and encodes a string.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_f10_archiver_before_fail_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    r.record("policy_raw", archiver.decodingFailurePolicy.rawValue)
    archiver.encode(NSString(string: "s"), forKey: "x")
    r.record("error_nil", archiver.error == nil)
    archiver.finishEncoding()
    r.record("data_length_positive", archiver.encodedData.count > 0)
}
