// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreFoundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_return_persistent_ref(_ r: Recorder) {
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
    let s = "probe.return_persistent_ref"
    let ref = kSecReturnPersistentRef as String
    wipe([s])
    let query = item([svc: s, acct: "leo"])
    r.record("add", add(query.merging([val: bytes("secret")]) { $1 }))
    func shape(_ extra: [String: Any]) -> [String: Any] {
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query.merging(extra) { $1 } as CFDictionary, &result)
        var seen: Any = "nil"
        if let value = result {
            if let fields = value as? [String: Any] {
                seen = fields.mapValues { kind($0) }
            } else {
                seen = kind(value)
            }
        }
        return ["status": Int(status), "result": seen]
    }
    r.record("alone", shape([ref: true]))
    r.record("with_data", shape([ref: true, retData: true]))
    r.record("with_attributes", shape([ref: true, retAttrs: true]))
    let object = kSecReturnRef as String
    r.record("with_data_and_attributes", shape([ref: true, retData: true, retAttrs: true]))
    r.record("with_reference", shape([ref: true, object: true]))
    r.record("with_reference_and_data", shape([ref: true, object: true, retData: true]))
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
        r.record("set_" + set, shape(extra))
        r.record("nil_set_" + set, Int(SecItemCopyMatching(query.merging(extra) { $1 } as CFDictionary, nil)))
    }
    wipe([s])
}
