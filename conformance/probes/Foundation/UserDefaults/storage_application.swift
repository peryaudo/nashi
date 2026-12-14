// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_storage_application(_ r: Recorder) {
    guard let domain = Bundle.main.bundleIdentifier else {
        r.record("bundleIdentifierAvailable", false)
        return
    }
    let d = UserDefaults.standard
    let key = "nashi.defaults.storage-app.key"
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
    d.set("application", forKey: key)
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
