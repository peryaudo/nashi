// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_userInfo_after_assumesTopLevelDictionary(_ r: Recorder) {
    struct Seen: Decodable {
        var count: Int
        var keys: [String]
        init(from decoder: any Decoder) throws {
            count = decoder.userInfo.count
            keys = decoder.userInfo.keys.map { $0.rawValue }.sorted()
        }
    }
    let decoder = JSONDecoder()
    decoder.assumesTopLevelDictionary = true
    r.record("decoder_count", decoder.userInfo.count)
    r.record("decoder_keys", decoder.userInfo.keys.map { $0.rawValue }.sorted())
    let seen = try? decoder.decode(Seen.self, from: Data("\"a\": 1".utf8))
    r.record("seen_count", seen?.count ?? -1)
    r.record("seen_keys", seen?.keys ?? ["decode failed"])
}
