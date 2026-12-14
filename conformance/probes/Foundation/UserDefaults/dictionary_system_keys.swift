// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

import CoreFoundation

private func defaultsValueKind(_ value: Any) -> String {
    if let number = value as? NSNumber {
        if CFGetTypeID(number) == CFBooleanGetTypeID() { return "boolean" }
        let encoding = String(cString: number.objCType)
        return encoding == "f" || encoding == "d" ? "real" : "integer"
    }
    switch value {
    case is String: return "string"
    case is Data: return "data"
    case is Date: return "date"
    case is [Any]: return "array"
    case is [String: Any]: return "dictionary"
    default: return "other"
    }
}

func probe_Foundation_UserDefaults_dictionary_system_keys(_ r: Recorder) {
    let d = UserDefaults.standard
    let global = d.persistentDomain(forName: UserDefaults.globalDomain) ?? [:]
    let registration = d.volatileDomain(forName: UserDefaults.registrationDomain)
    let all = d.dictionaryRepresentation()
    r.record("global", global.mapValues(defaultsValueKind))
    r.record("registration", registration.mapValues(defaultsValueKind))
    r.record("represented", Set(global.keys).union(registration.keys).filter { all[$0] != nil }.sorted())
}
