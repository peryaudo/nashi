// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreFoundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_match_all_with_data(_ r: Recorder) {
    let cls = kSecClass as String
    let svc = kSecAttrService as String
    let acct = kSecAttrAccount as String
    let val = kSecValueData as String
    let acc = kSecAttrAccessible as String
    let limit = kSecMatchLimit as String
    let retData = kSecReturnData as String
    let retAttrs = kSecReturnAttributes as String
    func item(_ extra: [String: Any]) -> [String: Any] {
        var query: [String: Any] = [kSecClass as String: kSecClassGenericPassword]
        for (key, value) in extra { query[key] = value }
        return query
    }
    func bytes(_ text: String) -> Data { Data(text.utf8) }
    func wipe(_ services: [String]) {
        for service in services {
            _ = SecItemDelete(item([kSecAttrService as String: service]) as CFDictionary)
        }
    }
    func add(_ query: [String: Any]) -> Int { Int(SecItemAdd(query as CFDictionary, nil)) }
    func kind(_ value: Any) -> String {
        if let data = value as? Data { return data.isEmpty ? "data_empty" : "data" }
        if value is String { return "string" }
        if value is [Any] { return "array" }
        if value is [String: Any] { return "dictionary" }
        if value is Date { return "date" }
        if let number = value as? NSNumber {
            return CFGetTypeID(number as CFTypeRef) == CFBooleanGetTypeID() ? "bool" : "number"
        }
        return "other"
    }
    func describe(_ value: Any?) -> Any {
        guard let value = value else { return "nil" }
        if let data = value as? Data { return ["data": data.map { Int($0) }] }
        if let text = value as? String { return ["string": text] }
        if let list = value as? [Any] { return list.map { describe($0) } }
        if let fields = value as? [String: Any] {
            let stable = [kSecClass as String, kSecAttrService as String, kSecAttrAccount as String,
                          kSecValueData as String, kSecAttrAccessible as String, "sync", "tomb"]
            var out: [String: Any] = [:]
            for (key, field) in fields {
                if !stable.contains(key) {
                    out[key] = kind(field)
                } else if let number = field as? NSNumber {
                    out[key] = [kind(field): number.intValue]
                } else {
                    out[key] = describe(field)
                }
            }
            return out
        }
        return kind(value)
    }
    func copy(_ query: [String: Any]) -> [String: Any] {
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        return ["status": Int(status), "result": describe(result)]
    }
    let s = "probe.match_all_with_data"
    wipe([s])
    r.record("add_x", add(item([svc: s, acct: "x", val: bytes("1")])))
    r.record("add_y", add(item([svc: s, acct: "y", val: bytes("2")])))
    let query = item([svc: s, limit: kSecMatchLimitAll])
    r.record("data", copy(query.merging([retData: true]) { $1 }))
    r.record("data_and_attributes", copy(query.merging([retData: true, retAttrs: true]) { $1 }))
    r.record("no_return_key", copy(query))
    r.record("data_number_2", copy(item([svc: s, retData: true, limit: 2])))
    wipe([s])
    // Two items, one of them without data, under each return key alone.
    let t = "probe.match_all_with_data.mixed"
    wipe([t])
    r.record("add_with", add(item([svc: t, acct: "with", val: bytes("1")])))
    r.record("add_bare", add(item([svc: t, acct: "bare"])))
    func shaped(_ result: CFTypeRef?) -> Any {
        guard let value = result else { return "nil" }
        if let list = value as? [Any] {
            return list.map { element -> Any in
                if let fields = element as? [String: Any] { return fields.mapValues { kind($0) } }
                return kind(element)
            }
        }
        if let fields = value as? [String: Any] { return fields.mapValues { kind($0) } }
        return kind(value)
    }
    let returns: [(String, CFString)] = [
        ("data", kSecReturnData), ("attributes", kSecReturnAttributes),
        ("ref", kSecReturnRef), ("persistent", kSecReturnPersistentRef),
    ]
    for (name, key) in returns {
        var result: CFTypeRef?
        let request = item([svc: t, limit: kSecMatchLimitAll, key as String: true])
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        r.record("mixed_" + name, ["status": Int(status), "count": (result as? [Any])?.count ?? -1,
                                   "result": shaped(result)])
    }
    wipe([t])
    // Items without data that come first, and between two others, in the order a search gives
    // items in: that of the SHA-1 of the account, "lacks" before "with", and "x", "kept", "with".
    // The items with data are added first.
    let orders: [(String, [(String, String?)])] = [
        ("bare_first", [("with", "1"), ("lacks", nil)]),
        ("bare_between", [("x", "1"), ("with", "2"), ("kept", nil)]),
    ]
    let keySets: [(String, [String])] = [
        ("data", [retData]),
        ("data_attributes", [retData, retAttrs]),
        ("data_ref", [retData, kSecReturnRef as String]),
        ("data_persistent", [retData, kSecReturnPersistentRef as String]),
    ]
    // -2 and -5 are asked beside -1: a negative number need not stand for all.
    let limits: [(String, Any)] = [
        ("all", kSecMatchLimitAll), ("negative", -1), ("two", 2),
        ("negative_two", -2), ("negative_five", -5),
    ]
    for (order, accounts) in orders {
        let u = "probe.match_all_with_data." + order
        wipe([u])
        for (account, text) in accounts {
            var fields: [String: Any] = [svc: u, acct: account]
            if let text = text { fields[val] = bytes(text) }
            r.record(order + "_add_" + account, add(item(fields)))
        }
        for (name, keys) in keySets {
            for (limitName, count) in limits {
                var request = item([svc: u, limit: count])
                for key in keys { request[key] = true }
                r.record(order + "_" + name + "_" + limitName, copy(request))
            }
        }
        wipe([u])
    }
    // A search for data alone where no item it takes has data: none of the items has data, or the
    // first two in search order, "lacks" and "kept", have none and the third, "with", has.
    let none = "probe.match_all_with_data.none"
    wipe([none])
    r.record("none_add_lacks", add(item([svc: none, acct: "lacks"])))
    r.record("none_add_kept", add(item([svc: none, acct: "kept"])))
    for (limitName, count) in limits {
        r.record("none_data_" + limitName, copy(item([svc: none, limit: count, retData: true])))
    }
    wipe([none])
    let late = "probe.match_all_with_data.late"
    wipe([late])
    r.record("late_add_with", add(item([svc: late, acct: "with", val: bytes("1")])))
    r.record("late_add_lacks", add(item([svc: late, acct: "lacks"])))
    r.record("late_add_kept", add(item([svc: late, acct: "kept"])))
    r.record("late_data_two", copy(item([svc: late, limit: 2, retData: true])))
    wipe([late])
    // A negative limit where exactly one item matches: an array, or the value itself.
    let only = "probe.match_all_with_data.only"
    wipe([only])
    r.record("only_add", add(item([svc: only, acct: "x", val: bytes("1")])))
    for (limitName, count) in [("negative", -1), ("negative_two", -2)] {
        r.record("only_data_" + limitName, copy(item([svc: only, limit: count, retData: true])))
        r.record("only_attributes_" + limitName, copy(item([svc: only, limit: count, retAttrs: true])))
    }
    wipe([only])
    // Negative limits far from zero. In 32 bits -4294967297 would read as -1.
    let far = "probe.match_all_with_data.far"
    wipe([far])
    r.record("far_add_x", add(item([svc: far, acct: "x", val: bytes("1")])))
    r.record("far_add_with", add(item([svc: far, acct: "with", val: bytes("2")])))
    let farLimits: [(String, Int)] = [
        ("int32_min", Int(Int32.min)), ("int_min", Int.min), ("beyond_int32", -4_294_967_297),
    ]
    for (limitName, count) in farLimits {
        r.record("far_data_" + limitName, copy(item([svc: far, limit: count, retData: true])))
    }
    wipe([far])
}
