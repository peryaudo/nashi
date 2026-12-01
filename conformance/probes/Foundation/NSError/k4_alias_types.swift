// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_k4_alias_types(_ r: Recorder) {
    let string: NSString = "k4"
    let key: NSError.UserInfoKey = string
    let domain: NSErrorDomain = string
    r.record("key", key as String)
    r.record("domain", domain as String)
}
