// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreFoundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_malformed_limit_or_return_value(_ r: Recorder) {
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
    let s = "probe.malformed_limit"
    wipe([s])
    r.record("add_1", add(item([svc: s, acct: "l1"])))
    r.record("add_2", add(item([svc: s, acct: "l2"])))
    let query = item([svc: s, retAttrs: true])
    r.record("zero", copy(query.merging([limit: 0]) { $1 }))
    r.record("negative", copy(query.merging([limit: -1]) { $1 }))
    r.record("unknown_string", copy(query.merging([limit: "some"]) { $1 }))
    r.record("return_string", copy(item([svc: s, retData: "yes"])))
    r.record("delete_zero", delete(item([svc: s, limit: 0])))
    r.record("left", copy(query.merging([limit: kSecMatchLimitAll]) { $1 }))
    r.record("fraction", copy(query.merging([limit: 1.5]) { $1 }))
    r.record("not_a_number", copy(query.merging([limit: Double.nan]) { $1 }))
    r.record("boolean", copy(query.merging([limit: true]) { $1 }))
    wipe([s])
    // An add with a match limit, and whether it stored the item.
    let limits: [(String, Any)] = [
        ("number", 1), ("one", kSecMatchLimitOne), ("all", kSecMatchLimitAll), ("zero", 0),
    ]
    for (name, value) in limits {
        let t = s + ".add_" + name
        wipe([t])
        r.record("add_limit_" + name, add(item([svc: t, acct: "a", limit: value])))
        var result: CFTypeRef?
        let status = SecItemCopyMatching(item([svc: t]) as CFDictionary, &result)
        r.record("after_add_limit_" + name, Int(status))
        wipe([t])
    }
    // An add with a match limit where the same service and account are taken.
    let taken = s + ".taken"
    wipe([taken])
    r.record("add_taken", add(item([svc: taken, acct: "a", val: bytes("old")])))
    r.record("add_limit_taken", add(item([svc: taken, acct: "a", val: bytes("new"), limit: 1])))
    r.record("taken_after", copy(item([svc: taken, retData: true])))
    wipe([taken])
    // An add with a match limit and one return key: what a result that held a marker holds after it.
    let marker = NSString(string: "marker")
    let returns: [(String, CFString)] = [
        ("data", kSecReturnData), ("attributes", kSecReturnAttributes),
        ("ref", kSecReturnRef), ("persistent", kSecReturnPersistentRef),
    ]
    for (name, key) in returns {
        let t = s + ".returning_" + name
        wipe([t])
        var result: CFTypeRef? = marker
        let request = item([svc: t, acct: "a", val: bytes("v"), limit: 1, key as String: true])
        let status = SecItemAdd(request as CFDictionary, &result)
        // No bytes of a reference are recorded.
        var held: Any = "nil"
        if let value = result {
            if let text = value as? String, text == "marker" {
                held = "marker"
            } else if let fields = value as? [String: Any] {
                held = fields.mapValues { kind($0) }
            } else {
                held = kind(value)
            }
        }
        r.record("returning_" + name, ["status": Int(status), "result": held])
        var found: CFTypeRef?
        r.record("after_returning_" + name, Int(SecItemCopyMatching(item([svc: t]) as CFDictionary, &found)))
        wipe([t])
    }
}
