// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_userInfo_replace_whole_dictionary(_ r: Recorder) {
    let decoder = JSONDecoder()
    decoder.userInfo = [CodingUserInfoKey(rawValue: "a")!: 1, CodingUserInfoKey(rawValue: "b")!: 2]
    decoder.userInfo = [CodingUserInfoKey(rawValue: "c")!: "three"]
    r.record("keys", decoder.userInfo.keys.map { $0.rawValue }.sorted())
}
