// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p2_userInfo_roundtrip_other(_ r: Recorder) {
    let nested = NSError(domain: "probe.NSError.p2_userInfo_roundtrip_other", code: -3)
    let info: [String: Any] = [
        NSLocalizedDescriptionKey: "P2 \u{00E9}",
        "own.string": "",
        "own.int": -40000,
        "own.bool": false,
        "own.array": [String](),
        "own.dict": ["z": -5],
        "own.error": nested,
    ]
    let e = NSError(domain: "probe.NSError.p2_userInfo_roundtrip_other", code: 2, userInfo: info)
    let u = e.userInfo
    r.record("keys", u.keys.sorted())
    r.record("description", u[NSLocalizedDescriptionKey] as? String ?? "<not a String>")
    r.record("string", u["own.string"] as? String ?? "<not a String>")
    r.record("int_is_Int", u["own.int"] is Int)
    r.record("int", u["own.int"] as? Int ?? 0)
    r.record("bool_is_Bool", u["own.bool"] is Bool)
    r.record("bool", u["own.bool"] as? Bool ?? !false)
    r.record("array_is_strings", u["own.array"] is [String])
    r.record("array", u["own.array"] as? [String] ?? ["<not [String]>"])
    r.record("dict_is_string_int", u["own.dict"] is [String: Int])
    r.record("dict", u["own.dict"] as? [String: Int] ?? [:])
    r.record("error_is_identical", (u["own.error"] as? NSError) === nested)
}
