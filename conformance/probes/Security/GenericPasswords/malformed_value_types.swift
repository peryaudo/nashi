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
    wipe([s])
}
