// SPDX-License-Identifier: Apache-2.0
// K5: as the public probe k5_supports_secure_coding, with other Foundation classes.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_k5_supports_secure_coding_other(_ r: Recorder) {
    let classes: [(String, AnyClass)] = [("NSMutableArray", NSMutableArray.self), ("NSMutableDictionary", NSMutableDictionary.self), ("NSMutableData", NSMutableData.self), ("NSOrderedSet", NSOrderedSet.self), ("NSUUID", NSUUID.self), ("NSTimeZone", NSTimeZone.self)]
    var out: [String: Any] = [:]
    for (name, cls) in classes { out[name] = ((cls as? NSSecureCoding.Type)?.supportsSecureCoding) as Any }
    r.record("supports_secure_coding", out)
}
