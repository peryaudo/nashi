// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_c7_nested_generic_Outer {
    enum Inner: Error {
        case a
    }
}

struct PE_c7_nested_generic_G<T>: Error {}

func probe_Foundation_NSError_c7_nested_generic(_ r: Recorder) {
    let nested = PE_c7_nested_generic_Outer.Inner.a as NSError
    let gi = PE_c7_nested_generic_G<Int>() as NSError
    let gs = PE_c7_nested_generic_G<String>() as NSError
    r.record("nested_is_reflecting", nested.domain == String(reflecting: PE_c7_nested_generic_Outer.Inner.self))
    r.record("nested_contains_outer", nested.domain.contains("PE_c7_nested_generic_Outer"))
    r.record("generic_int_is_reflecting", gi.domain == String(reflecting: PE_c7_nested_generic_G<Int>.self))
    r.record("generic_string_is_reflecting", gs.domain == String(reflecting: PE_c7_nested_generic_G<String>.self))
    r.record("generic_same_domain", gi.domain == gs.domain)
}
