// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_userInfo_set_get(_ r: Recorder) {
    let decoder = JSONDecoder()
    let key = CodingUserInfoKey(rawValue: "k")!
    decoder.userInfo = [key: 5]
    r.record("count", decoder.userInfo.count)
    r.record("value", (decoder.userInfo[key] as? Int) ?? -1)
}
