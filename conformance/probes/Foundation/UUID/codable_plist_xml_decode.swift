// SPDX-License-Identifier: Apache-2.0
// PropertyListDecoder of [UUID] from XML text, one string in each letter case.
import Foundation
import ProbeKit

private func bytes(_ u: UUID) -> [Int] { withUnsafeBytes(of: u.uuid) { $0.map { Int($0) } } }

func probe_Foundation_UUID_codable_plist_xml_decode(_ r: Recorder) {
    let text = """
    <?xml version="1.0" encoding="UTF-8"?>
    <plist version="1.0">
    <array>
    <string>FFFFFFFF-FFFF-FFFF-FFFF-FFFFFFFFFFFF</string>
    <string>e621e1f8-c36c-495a-93fc-0c247a3e6e5f</string>
    </array>
    </plist>
    """
    let back = try? PropertyListDecoder().decode([UUID].self, from: Data(text.utf8))
    r.record("bytes", back?.map { bytes($0) })
}
