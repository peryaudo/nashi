// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_storage_application_location(_ r: Recorder) {
    guard let domain = Bundle.main.bundleIdentifier else {
        r.record("bundleIdentifierAvailable", false)
        return
    }
    let defaults = UserDefaults.standard
    let key = "nashi.defaults.application-storage-location.marker"
    let marker = "application-storage-location"
    let preferences = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)
        .appendingPathComponent("Library", isDirectory: true)
        .appendingPathComponent("Preferences", isDirectory: true)
    let files = FileManager.default

    defaults.removeObject(forKey: key)
    defer {
        defaults.removeObject(forKey: key)
        _ = defaults.synchronize()
    }
    defaults.set(marker, forKey: key)
    r.record("synchronized", defaults.synchronize())
    r.record("persistentValue", defaults.persistentDomain(forName: domain)?[key] as? String)

    var remainingEntries = 128
    var remainingBytes = 8 * 1024 * 1024
    var complete = true
    var matches: [String] = []

    func scan(_ directory: URL, prefix: String, depth: Int) {
        guard depth <= 8, let names = try? files.contentsOfDirectory(atPath: directory.path) else {
            complete = false
            return
        }
        for name in names.sorted() {
            guard remainingEntries > 0 else {
                complete = false
                return
            }
            remainingEntries -= 1
            let relative = prefix + name
            let url = directory.appendingPathComponent(name)
            guard let attributes = try? files.attributesOfItem(atPath: url.path),
                  let type = attributes[.type] as? FileAttributeType else {
                complete = false
                continue
            }
            if type == .typeDirectory {
                scan(url, prefix: relative + "/", depth: depth + 1)
            }
            if type == .typeRegular {
                guard let size = attributes[.size] as? Int, size >= 0, size <= remainingBytes,
                      let bytes = try? Data(contentsOf: url), bytes.count <= remainingBytes else {
                    complete = false
                    continue
                }
                remainingBytes -= bytes.count
                if let plist = try? PropertyListSerialization.propertyList(
                    from: bytes, options: [], format: nil
                ), let values = plist as? [String: Any], values[key] as? String == marker {
                    matches.append(relative == domain + ".plist" ? "<bundle identifier>.plist" : relative)
                }
            }
        }
    }

    scan(preferences, prefix: "", depth: 0)
    r.record("scanComplete", complete)
    r.record("matchingPropertyLists", matches.sorted())
}
