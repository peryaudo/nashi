// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_b8_description_Payload: Error {
    case a(Int)
}

struct PE_b8_description_Custom: Error, CustomStringConvertible {
    var description: String { "CUSTOM-TEXT" }
}

struct PE_b8_description_Debug: Error, CustomDebugStringConvertible {
    var debugDescription: String { "CUSTOM-DEBUG-TEXT" }
}

func probe_Foundation_NSError_b8_description(_ r: Recorder) {
    let p = PE_b8_description_Payload.a(5)
    r.record("payload_description_equal", (p as NSError).description == String(describing: p))
    let c = PE_b8_description_Custom()
    r.record("custom_description", (c as NSError).description)
    r.record("custom_description_equal", (c as NSError).description == String(describing: c))
    let g = PE_b8_description_Debug()
    r.record("debug_debugDescription", (g as NSError).debugDescription)
    r.record("debug_debugDescription_equal", (g as NSError).debugDescription == String(reflecting: g))
}
