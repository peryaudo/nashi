// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_storage_application(_ r: Recorder) {
    guard let domain = Bundle.main.bundleIdentifier else {
        r.record("bundleIdentifierAvailable", false)
        return
    }
    let defaults = UserDefaults.standard
    let key = "nashi.defaults.storage-application.synchronization"
    let folder = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)
        .appendingPathComponent("Library", isDirectory: true)
        .appendingPathComponent("Preferences", isDirectory: true)
    let file = folder.appendingPathComponent(domain + ".plist")
    let files = FileManager.default

    func inspect(_ phase: String) {
        let persistent = defaults.persistentDomain(forName: domain)
        r.record(phase + ".persistentDomainExists", persistent != nil)
        r.record(phase + ".persistentKeyExists", persistent?[key] != nil)
        r.record(phase + ".persistentValue", persistent?[key] as? String)
        r.record(phase + ".fileExists", files.fileExists(atPath: file.path))
        let bytes = try? Data(contentsOf: file)
        r.record(phase + ".readSucceeded", bytes != nil)
        r.record(phase + ".header", bytes.map { Array($0.prefix(8)) })
        let plist = bytes.flatMap {
            try? PropertyListSerialization.propertyList(from: $0, options: [], format: nil)
        }
        r.record(phase + ".decodeSucceeded", plist != nil)
        let dictionary = plist as? [String: Any]
        r.record(phase + ".dictionaryRoot", dictionary != nil)
        let value = dictionary?[key]
        if let string = value as? String {
            r.record(phase + ".decodedType", "string")
            r.record(phase + ".decodedValue", string)
        } else if let value {
            switch value {
            case is NSNumber: r.record(phase + ".decodedType", "number")
            case is Data: r.record(phase + ".decodedType", "data")
            case is Date: r.record(phase + ".decodedType", "date")
            case is [Any]: r.record(phase + ".decodedType", "array")
            case is [String: Any]: r.record(phase + ".decodedType", "dictionary")
            default: r.record(phase + ".decodedType", "other")
            }
            let encoded = try? PropertyListSerialization.data(
                fromPropertyList: [value], format: .xml, options: 0
            )
            r.record(phase + ".decodedValue", encoded.map { String(decoding: $0, as: UTF8.self) })
        } else {
            r.record(phase + ".decodedType", nil as String?)
            r.record(phase + ".decodedValue", nil as String?)
        }
    }

    r.record("directoryAtEntry", files.fileExists(atPath: folder.path))
    if defaults.persistentDomain(forName: domain)?[key] != nil {
        defaults.removeObject(forKey: key)
        _ = defaults.synchronize()
    }
    defaults.set("application", forKey: key)
    inspect("beforeSynchronize")
    r.record("synchronized", defaults.synchronize())
    inspect("afterSynchronize")
    defaults.removeObject(forKey: key)
    _ = defaults.synchronize()
    r.record("existsAfterRemoval", files.fileExists(atPath: file.path))
}
