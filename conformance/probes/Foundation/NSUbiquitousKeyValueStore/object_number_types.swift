// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_object_number_types(_ r: Recorder) {
    let s = NSUbiquitousKeyValueStore.default
    let key = "nashi.kvs.object_number_types"
    s.removeObject(forKey: key)
    defer { s.removeObject(forKey: key) }
    let trueNumber = NSNumber(value: true)
    let falseNumber = NSNumber(value: false)
    let values: [Any] = [true, Int64(-17), Double(1.25), Float(0.1), UInt64.max]
    for (index, value) in values.enumerated() {
        s.set(value, forKey: key)
        for (label, stored) in [("object", s.object(forKey: key)), ("dictionary", s.dictionaryRepresentation[key])] {
            let number = stored as? NSNumber
            r.record(label + String(index), [
                "encoding": number.map { String(cString: $0.objCType) } ?? "nil",
                "sameAsTrue": number.map { $0 === trueNumber } == true ? "true" : "false",
                "sameAsFalse": number.map { $0 === falseNumber } == true ? "true" : "false",
                "value": number?.stringValue ?? "nil"
            ])
        }
    }
}
