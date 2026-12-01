// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e5_lone_surrogate_utf8(_ r: Recorder) {
    func dat(_ d: Data?) -> [String: Any] { guard let d else { return ["nil": true] }; return ["nil": false, "bytes": d.map { Int($0) }] }
    r.record("data", dat(NSString(characters: [UInt16]([0x61, 0xD83D]), length: 2).data(using: NSUTF8StringEncoding)))
}
