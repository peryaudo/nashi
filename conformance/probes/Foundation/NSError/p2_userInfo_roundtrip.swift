// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p2_userInfo_roundtrip(_ r: Recorder) {
    let nested = NSError(domain: "probe.NSError.p2_userInfo_roundtrip", code: 9)
    let info: [String: Any] = [
        NSLocalizedDescriptionKey: "P2-DESC",
        "own.string": "v",
        "own.int": 17,
        "own.bool": true,
        "own.array": ["x", "y"],
        "own.dict": ["n": 1, "m": 2],
        "own.error": nested,
    ]
    let e = NSError(domain: "probe.NSError.p2_userInfo_roundtrip", code: 2, userInfo: info)
    let u = e.userInfo
    r.record("keys", u.keys.sorted())
    r.record("description", u[NSLocalizedDescriptionKey] as? String ?? "<not a String>")
    r.record("string", u["own.string"] as? String ?? "<not a String>")
    r.record("int_is_Int", u["own.int"] is Int)
    r.record("int", u["own.int"] as? Int ?? 0)
    r.record("bool_is_Bool", u["own.bool"] is Bool)
    r.record("bool", u["own.bool"] as? Bool ?? !true)
    r.record("array_is_strings", u["own.array"] is [String])
    r.record("array", u["own.array"] as? [String] ?? ["<not [String]>"])
    r.record("dict_is_string_int", u["own.dict"] is [String: Int])
    r.record("dict", u["own.dict"] as? [String: Int] ?? [:])
    r.record("error_is_identical", (u["own.error"] as? NSError) === nested)
}
