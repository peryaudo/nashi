// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b16_description_facts_other_E: Error {
    case p(String)
    case q
}

struct PE_b16_description_facts_other_S: Error {
    var name: String
    var count: Int
}

func probe_Foundation_NSError_b16_description_facts_other(_ r: Recorder) {
    let values: [(String, any Error, String, String)] = [
        ("payload", PE_b16_description_facts_other_E.p("s"), String(reflecting: PE_b16_description_facts_other_E.p("s")), String(describing: PE_b16_description_facts_other_E.p("s"))),
        ("no_payload", PE_b16_description_facts_other_E.q, String(reflecting: PE_b16_description_facts_other_E.q), String(describing: PE_b16_description_facts_other_E.q)),
        ("struct", PE_b16_description_facts_other_S(name: "t", count: 2), String(reflecting: PE_b16_description_facts_other_S(name: "t", count: 2)), String(describing: PE_b16_description_facts_other_S(name: "t", count: 2))),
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
