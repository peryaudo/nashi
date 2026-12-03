// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b16_description_facts_E: Error {
    case p(Int)
    case q
}

struct PE_b16_description_facts_S: Error {
    var x: Int
}

func probe_Foundation_NSError_b16_description_facts(_ r: Recorder) {
    let values: [(String, any Error, String, String)] = [
        ("payload", PE_b16_description_facts_E.p(1), String(reflecting: PE_b16_description_facts_E.p(1)), String(describing: PE_b16_description_facts_E.p(1))),
        ("no_payload", PE_b16_description_facts_E.q, String(reflecting: PE_b16_description_facts_E.q), String(describing: PE_b16_description_facts_E.q)),
        ("struct", PE_b16_description_facts_S(x: 1), String(reflecting: PE_b16_description_facts_S(x: 1)), String(describing: PE_b16_description_facts_S(x: 1))),
    ]
    for (name, v, reflecting, describing) in values {
        let n = v as NSError
        let texts = [n.description, String(describing: n), "\(n)"]
        r.record(name + "_equals_reflecting", texts.map { $0 == reflecting })
        r.record(name + "_equals_describing", texts.map { $0 == describing })
        r.record(name + "_debugDescription_equals_description", n.debugDescription == n.description)
        r.record(name + "_reflecting_equals_describing", reflecting == describing)
    }
}
