// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreFoundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_return_attributes_only(_ r: Recorder) {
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
    let s = "probe.return_attributes_only"
    wipe([s])
    let query = item([svc: s, acct: "hana"])
    r.record("add", add(query.merging([val: bytes("secret")]) { $1 }))
    r.record("attributes", copy(query.merging([retAttrs: true]) { $1 }))
    func digest(_ account: String) -> Data? {
        var result: CFTypeRef?
        _ = SecItemCopyMatching(item([svc: s, acct: account, retAttrs: true]) as CFDictionary, &result)
        return (result as? [String: Any])?["sha1"] as? Data
    }
    r.record("add_same_data", add(item([svc: s, acct: "iris", val: bytes("secret")])))
    r.record("add_other_data", add(item([svc: s, acct: "juri", val: bytes("another secret, longer than twenty bytes")])))
    let first = digest("hana")
    r.record("sha1_length", first?.count ?? -1)
    r.record("sha1_length_other_data", digest("juri")?.count ?? -1)
    r.record("sha1_equal_for_equal_data", first != nil && first == digest("iris"))
    r.record("sha1_equal_for_other_data", first != nil && first == digest("juri"))
    r.record("update_data", Int(SecItemUpdate(query as CFDictionary, [val: bytes("changed")] as CFDictionary)))
    let updated = digest("hana")
    r.record("sha1_changed_by_data", updated != first)
    r.record("update_account", Int(SecItemUpdate(query as CFDictionary, [acct: "kana"] as CFDictionary)))
    r.record("sha1_changed_by_account", digest("kana") != updated)
    wipe([s])
}
