// SPDX-License-Identifier: Apache-2.0
// An NSArray whose first element is an NSNumber cast to [UUID].
import Foundation
import ProbeKit

private let example = UUID(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")!

func probe_Foundation_UUID_bridge_array_foreign_element(_ r: Recorder) {
    let arr = NSArray(array: [NSNumber(value: 5), example as NSUUID])
    let cast = arr as? [UUID]
    r.record("isNil", cast == nil)
    r.record("count", cast?.count)
}
