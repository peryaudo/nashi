// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreFoundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_match_limit_shapes(_ r: Recorder) {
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
    let s = "probe.match_limit_shapes"
    wipe([s])
    for name in ["n1", "n2", "n3"] {
        r.record("add_" + name, add(item([svc: s, acct: name, val: bytes(name)])))
    }
    let query = item([svc: s, retAttrs: true])
    r.record("no_limit", copy(query))
    r.record("one", copy(query.merging([limit: kSecMatchLimitOne]) { $1 }))
    r.record("all", copy(query.merging([limit: kSecMatchLimitAll]) { $1 }))
    r.record("number_1", copy(query.merging([limit: 1]) { $1 }))
    r.record("number_2", copy(query.merging([limit: 2]) { $1 }))
    r.record("number_10", copy(query.merging([limit: 10]) { $1 }))
    wipe([s])
}
