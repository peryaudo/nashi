// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreFoundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_add_with_return_keys(_ r: Recorder) {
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
    let s = "probe.add_with_return_keys"
    wipe([s])
    func added(_ account: String, _ extra: [String: Any]) -> [String: Any] {
        var result: CFTypeRef?
        let request = item([svc: s, acct: account, val: bytes("secret")]).merging(extra) { $1 }
        let status = SecItemAdd(request as CFDictionary, &result)
        return ["status": Int(status), "result": describe(result)]
    }
    r.record("plain", added("a", [:]))
    r.record("data", added("b", [retData: true]))
    r.record("attributes", added("c", [retAttrs: true]))
    r.record("both", added("d", [retData: true, retAttrs: true]))
    r.record("nil_pointer", add(item([svc: s, acct: "e", retData: true])))
    let ref = kSecReturnRef as String
    let persistent = kSecReturnPersistentRef as String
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
    func referenced(_ account: String, _ extra: [String: Any]) -> [String: Any] {
        var result: CFTypeRef?
        let request = item([svc: s, acct: account, val: bytes("secret")]).merging(extra) { $1 }
        let status = SecItemAdd(request as CFDictionary, &result)
        return ["status": Int(status), "result": shaped(result)]
    }
    r.record("ref", referenced("f", [ref: true]))
    r.record("ref_and_data", referenced("g", [ref: true, retData: true]))
    r.record("ref_and_attributes", referenced("h", [ref: true, retAttrs: true]))
    r.record("persistent", referenced("i", [persistent: true]))
    r.record("persistent_and_data", referenced("j", [persistent: true, retData: true]))
    r.record("persistent_and_attributes", referenced("k", [persistent: true, retAttrs: true]))
    r.record("both_references", referenced("l", [ref: true, persistent: true]))
    // Every set of the four return keys: bit n of the mask asks for the n-th key.
    let returnKeys: [(String, String)] = [
        ("data", retData), ("attributes", retAttrs),
        ("ref", kSecReturnRef as String), ("persistent", kSecReturnPersistentRef as String),
    ]
    for mask in 0..<16 {
        var extra: [String: Any] = [:]
        var names: [String] = []
        for (bit, pair) in returnKeys.enumerated() where mask & (1 << bit) != 0 {
            extra[pair.1] = true
            names.append(pair.0)
        }
        let set = names.isEmpty ? "none" : names.joined(separator: "_")
        r.record("set_" + set, referenced("set " + set, extra))
        let request = item([svc: s, acct: "nil " + set, val: bytes("secret")]).merging(extra) { $1 }
        r.record("nil_set_" + set, add(request))
    }
    wipe([s])
}
