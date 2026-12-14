// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_storage_suite_variant(_ r: Recorder) {
    let domain = "nashi.defaults.storage-variant"
    let d = UserDefaults(suiteName: domain)!
    let key = "nashi.defaults.storage-variant.key"
    let folder = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)
        .appendingPathComponent("Library", isDirectory: true)
        .appendingPathComponent("Preferences", isDirectory: true)
    let file = folder.appendingPathComponent(domain + ".plist")
    let fm = FileManager.default
    defer {
        d.removeObject(forKey: key)
        _ = d.synchronize()
    }
    r.record("directoryAtEntry", fm.fileExists(atPath: folder.path))
    d.set("other suite", forKey: key)
    r.record("beforeSynchronize", fm.fileExists(atPath: file.path))
    r.record("synchronized", d.synchronize())
    r.record("afterSynchronize", fm.fileExists(atPath: file.path))
    if let bytes = try? Data(contentsOf: file) {
        r.record("header", Array(bytes.prefix(8)))
        let plist = try? PropertyListSerialization.propertyList(from: bytes, options: [], format: nil)
        r.record("stored", (plist as? [String: Any])?[key] as? String)
    }
    d.removeObject(forKey: key)
    _ = d.synchronize()
    r.record("existsAfterRemoval", fm.fileExists(atPath: file.path))
}
