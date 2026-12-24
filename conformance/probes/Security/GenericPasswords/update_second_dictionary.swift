// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreFoundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_update_second_dictionary(_ r: Recorder) {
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
    let s = "probe.update_second_dictionary"
    wipe([s])
    let query = item([svc: s, acct: "uma"])
    r.record("add", add(query.merging([val: bytes("old")]) { $1 }))
    r.record("empty", update(query, [:]))
    r.record("class", update(query, [cls: kSecClassGenericPassword, val: bytes("a")]))
    r.record("return_key", update(query, [retData: true, val: bytes("b")]))
    r.record("match_limit", update(query, [limit: kSecMatchLimitOne, val: bytes("c")]))
    r.record("stored", copy(query.merging([retData: true]) { $1 }))
    let nobody = item([svc: s, acct: "nobody"])
    r.record("empty_on_missing", update(nobody, [:]))
    r.record("faulty_on_missing", update(nobody, [cls: kSecClassGenericPassword]))
    r.record("data_false_in_query", update(query.merging([retData: false]) { $1 }, [val: bytes("d")]))
    r.record("attributes_false_in_query", update(query.merging([retAttrs: false]) { $1 }, [val: bytes("e")]))
    r.record("stored_after_false", copy(query.merging([retData: true]) { $1 }))
    // Two faults at once, chosen so that each alone has another status.
    r.record("return_key_and_class", update(query.merging([retData: true]) { $1 }, [cls: kSecClassGenericPassword]))
    r.record("unknown_class_and_return_key", update([cls: "nosuchclass", svc: s], [retData: true]))
    r.record("unknown_key_and_class", update(query.merging(["nosuchkey": "1"]) { $1 }, [cls: kSecClassGenericPassword]))
    r.record("no_class_and_class", update([svc: s], [cls: kSecClassGenericPassword]))
    r.record("return_key_and_empty", update(query.merging([retData: true]) { $1 }, [:]))
    wipe([s])
}
