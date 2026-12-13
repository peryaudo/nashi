// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_assign_case_conflict_winner_other_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let inputs = [("ACCEPT-EXTRA", "9"), ("Accept-Extra", "10")]
    // Every dictionary stays alive, so the tables have separate addresses and hash seeds.
    var alive: [[String: String]] = []
    var orders = Set<String>()
    var pairs = Set<String>()
    var countsAlwaysOne = true
    var nameIsFirstIterated = true, nameIsLastIterated = true
    var valueIsFirstIterated = true, valueIsLastIterated = true
    for i in 0..<96 {
        var d = [String: String](minimumCapacity: 1 << (i % 12))
        for (k, v) in (i / 12 % 2 == 0 ? inputs : inputs.reversed()) { d[k] = v }
        alive.append(d)
        let iterated = d.map { (name: $0.key, value: $0.value) }
        orders.insert(iterated.map { $0.name }.joined(separator: ","))
        var q = URLRequest(url: u)
        q.allHTTPHeaderFields = d
        let f = q.allHTTPHeaderFields ?? [:]
        guard f.count == 1, let kept = f.first else {
            countsAlwaysOne = false
            continue
        }
        pairs.insert(kept.key + "=" + kept.value)
        nameIsFirstIterated = nameIsFirstIterated && kept.key == iterated[0].name
        nameIsLastIterated = nameIsLastIterated && kept.key == iterated[1].name
        valueIsFirstIterated = valueIsFirstIterated && kept.value == iterated[0].value
        valueIsLastIterated = valueIsLastIterated && kept.value == iterated[1].value
    }
    r.record("observedBothOrders", orders.count == 2)
    r.record("countsAlwaysOne", countsAlwaysOne)
    r.record("retainedPairs", pairs.sorted())
    r.record("nameIsFirstIterated", nameIsFirstIterated)
    r.record("nameIsLastIterated", nameIsLastIterated)
    r.record("valueIsFirstIterated", valueIsFirstIterated)
    r.record("valueIsLastIterated", valueIsLastIterated)
}
