// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_object_round_trip(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.object_round_trip")!
    let key = "nashi.defaults.object_round_trip.value"
    defer { d.removeObject(forKey: key) }
    let values: [Any] = [Int(1), true, Float(0.1), Double(0.1), Int8(-8), UInt64.max,
                         Date(timeIntervalSinceReferenceDate: 42.123456789), Data([0, 255]),
                         ["a", ["n": [2]]] as [Any], ["a": ["n": [2]]]]
    for (index, input) in values.enumerated() {
        d.set(input, forKey: key)
        let value = d.object(forKey: key)
        let label = String(index)
        r.record(label + ".int", (value as? Int).map { String($0) })
        r.record(label + ".bool", value as? Bool)
        r.record(label + ".float", (value as? Float).map { String($0.bitPattern, radix: 16) })
        r.record(label + ".double", (value as? Double).map { String($0.bitPattern, radix: 16) })
        r.record(label + ".int8", value as? Int8)
        r.record(label + ".uint64", (value as? UInt64).map { String($0) })
        r.record(label + ".date", (value as? Date).map { String($0.timeIntervalSinceReferenceDate.bitPattern, radix: 16) })
        r.record(label + ".data", (value as? Data).map { Array($0) })
        let array = value as? [Any]
        r.record(label + ".arrayCount", array?.count)
        r.record(label + ".arrayString", array?.first as? String)
        let nested = array?.last as? [String: [Int]]
        r.record(label + ".arrayNested", nested?["n"])
        let dictionary = value as? [String: [String: [Int]]]
        r.record(label + ".dictionaryNested", dictionary?["a"]?["n"])
    }
}
