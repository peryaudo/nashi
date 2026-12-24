// SPDX-License-Identifier: Apache-2.0
import Foundation
import Security
import ProbeKit

func probe_Security_GenericPasswords_query_breadth(_ r: Recorder) {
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
    func wipe(_ services: [String]) {
        for service in services {
            _ = SecItemDelete(item([kSecAttrService as String: service]) as CFDictionary)
        }
    }
    func add(_ query: [String: Any]) -> Int { Int(SecItemAdd(query as CFDictionary, nil)) }
    let s = "probe.query_breadth.one"
    let t = "probe.query_breadth.two"
    wipe([s, t])
    r.record("add_1", add(item([svc: s, acct: "probe.breadth.p"])))
    r.record("add_2", add(item([svc: s, acct: "probe.breadth.q"])))
    r.record("add_3", add(item([svc: t, acct: "probe.breadth.p"])))
    // Only the items this probe added are recorded, sorted, so that other items do not show.
    func found(_ query: [String: Any]) -> [String: Any] {
        var result: CFTypeRef?
        let request = query.merging([retAttrs: true, limit: kSecMatchLimitAll]) { $1 }
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        let list = result as? [[String: Any]] ?? []
        let names = list.compactMap { fields -> String? in
            guard let service = fields[svc] as? String, let account = fields[acct] as? String,
                  service == s || service == t else { return nil }
            return service + " " + account
        }
        return ["status": Int(status), "items": names.sorted()]
    }
    r.record("service_only", found(item([svc: s])))
    r.record("account_only", found(item([acct: "probe.breadth.p"])))
    r.record("class_only", found(item([:])))
    wipe([s, t])
}
