// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreFoundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_malformed_value_types(_ r: Recorder) {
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
    func delete(_ query: [String: Any]) -> Int { Int(SecItemDelete(query as CFDictionary)) }
    func update(_ query: [String: Any], _ changes: [String: Any]) -> Int {
        Int(SecItemUpdate(query as CFDictionary, changes as CFDictionary))
    }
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
    let s = "probe.malformed_value_types"
    wipe([s])
    r.record("add_item", add(item([svc: s, acct: "w", val: bytes("v")])))
    r.record("add_number_account", add(item([svc: s, acct: 7])))
    r.record("add_string_data", add(item([svc: s, acct: "z", val: "text"])))
    r.record("add_number_data", add(item([svc: s, acct: "n", val: 5])))
    r.record("search_number_service", copy(item([svc: 7])))
    r.record("search_data_account", copy(item([svc: s, acct: bytes("w"), retData: true])))
    r.record("update_string_data", update(item([svc: s, acct: "w"]), [val: "text"]))
    r.record("update_number_account", update(item([svc: s, acct: "w"]), [acct: 8]))
    r.record("delete_number_account", delete(item([svc: s, acct: 9])))
    r.record("stored", copy(item([svc: s, retAttrs: true, limit: kSecMatchLimitAll])))
    r.record("search_seven_string", copy(item([svc: s, acct: "7", retData: true])))
    r.record("search_seven_bytes", copy(item([svc: s, acct: Data([7, 0, 0, 0]), retData: true])))
    wipe([s])
    // Numbers that are no 32-bit integer, each under a service of its own.
    let accounts: [(String, Any)] = [
        ("bool", true), ("fraction", 1.5), ("beyond_int32", 4294967303),
    ]
    for (name, account) in accounts {
        let t = s + "." + name
        wipe([t])
        r.record("add_" + name, add(item([svc: t, acct: account, val: bytes(name)])))
        var result: CFTypeRef?
        let request = item([svc: t, acct: account, retAttrs: true])
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        let stored = (result as? [String: Any])?[acct]
        r.record("search_" + name, ["status": Int(status), "kind": stored.map { kind($0) } ?? "nil",
                                    "number": (stored as? NSNumber)?.doubleValue ?? -1])
        wipe([t])
    }
    // Two numbers with the same low 32 bits under one service.
    let low = s + ".low_bits"
    wipe([low])
    r.record("add_low_seven", add(item([svc: low, acct: 7, val: bytes("small")])))
    r.record("add_low_beyond", add(item([svc: low, acct: 4294967303, val: bytes("large")])))
    for (name, account) in [("seven", 7), ("beyond", 4294967303)] {
        var result: CFTypeRef?
        let request = item([svc: low, acct: account, retAttrs: true, retData: true])
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        let fields = result as? [String: Any]
        r.record("search_low_" + name, ["status": Int(status),
                                        "number": (fields?[acct] as? NSNumber)?.int64Value ?? -1,
                                        "data": describe(fields?[val])])
    }
    var all: CFTypeRef?
    let status = SecItemCopyMatching(item([svc: low, retAttrs: true, limit: kSecMatchLimitAll]) as CFDictionary, &all)
    r.record("low_bits_all", ["status": Int(status), "count": (all as? [Any])?.count ?? -1])
    wipe([low])
}
