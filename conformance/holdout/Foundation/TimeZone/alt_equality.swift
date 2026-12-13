// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_TimeZone_alt_equality(_ r: Recorder) {
    let pairs: [(String, String)] = [("Etc/UTC", "GMT"), ("Asia/Saigon", "Asia/Ho_Chi_Minh"), ("JST", "Asia/Tokyo"), ("GMT-7", "GMT-0700"), ("Europe/Paris", "Europe/Paris")]
    for (first, second) in pairs {
        let a = TimeZone(identifier: first)!
        let b = TimeZone(identifier: second)!
        r.record("\(first)|\(second).equal", a == b)
        r.record("\(first)|\(second).hash", a.hashValue == b.hashValue)
        let x = NSTimeZone(name: first)!
        let y = NSTimeZone(name: second)!
        r.record("\(first)|\(second).classEqual", x.isEqual(to: y as TimeZone))
        r.record("\(first)|\(second).classHash", x.hash == y.hash)
    }
}
