// SPDX-License-Identifier: Apache-2.0
// Decoding a keyed archive written out in the class name and keys Apple Foundation uses.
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

func probe_Foundation_ByteCountFormatter_archive_apple_layout_decodes(_ r: Recorder) {
    do {
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: Data(archive.utf8))
        unarchiver.requiresSecureCoding = false
        let decoded = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey)
        unarchiver.finishDecoding()
        guard let f = decoded as? ByteCountFormatter else {
            r.record("isFormatter", false)
            return
        }
        r.record("isFormatter", true)
        r.record("properties", [String(f.formattingContext.rawValue), String(f.countStyle.rawValue), String(f.allowsNonnumericFormatting), String(f.includesActualByteCount), String(f.isAdaptive), String(f.allowedUnits.rawValue), String(f.includesCount), String(f.includesUnit), String(f.zeroPadsFractionDigits)])
        let counts: [Int64] = [0, 1500, 1_572_864]
        r.record("strings", counts.map { f.string(fromByteCount: $0) })
    } catch {
        r.record("threw", true)
    }
}
