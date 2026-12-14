// SPDX-License-Identifier: Apache-2.0
// The hand-written archive of archive_apple_layout_decodes against the archiver's own entries.
import Foundation
import ProbeKit

private let archive = """
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>$archiver</key><string>NSKeyedArchiver</string>
<key>$objects</key><array>
<string>$null</string>
<dict>
<key>$class</key><dict><key>CF$UID</key><integer>2</integer></dict>
<key>NSActual</key><true/>
<key>NSFormattingContext</key><integer>2</integer>
<key>NSKBSize</key><integer>3</integer>
<key>NSNoAdaptive</key><true/>
<key>NSNoNonnumeric</key><true/>
<key>NSUnits</key><integer>4</integer>
<key>NSZeroPad</key><true/>
</dict>
<dict>
<key>$classes</key><array><string>NSByteCountFormatter</string><string>NSFormatter</string><string>NSObject</string></array>
<key>$classname</key><string>NSByteCountFormatter</string>
</dict>
</array>
<key>$top</key><dict><key>root</key><dict><key>CF$UID</key><integer>1</integer></dict></dict>
<key>$version</key><integer>100000</integer>
</dict></plist>
"""

private func objects(_ data: Data) throws -> [[String: Any]] {
    let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any]
    return (plist?["$objects"] as? [Any] ?? []).compactMap { $0 as? [String: Any] }
}

private func settings(_ objects: [[String: Any]]) -> NSDictionary? {
    guard var entry = objects.first(where: { $0["$classname"] == nil }) else { return nil }
    entry["$class"] = nil
    return entry as NSDictionary
}

private func classes(_ objects: [[String: Any]]) -> [String] {
    objects.compactMap { $0["$classes"] as? [String] }.first ?? []
}

func probe_Foundation_ByteCountFormatter_archive_apple_layout_matches(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.formattingContext = .standalone
    f.countStyle = .binary
    f.allowsNonnumericFormatting = false
    f.includesActualByteCount = true
    f.isAdaptive = false
    f.allowedUnits = .useMB
    f.zeroPadsFractionDigits = true
    do {
        let made = try objects(NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false))
        let written = try objects(Data(archive.utf8))
        r.record("classes", classes(made))
        r.record("sameClasses", classes(made) == classes(written))
        if let a = settings(made), let b = settings(written) {
            r.record("sameSettings", a.isEqual(b))
        } else {
            r.record("sameSettings", false)
        }
    } catch {
        r.record("threw", true)
    }
}
