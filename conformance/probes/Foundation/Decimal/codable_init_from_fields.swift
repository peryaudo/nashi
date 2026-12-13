// SPDX-License-Identifier: Apache-2.0
// init(from:) of a property list dictionary of the fields OSS names (U10).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_codable_init_from_fields(_ r: Recorder) {
    let xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><array>" + "<dict><key>exponent</key><integer>-2</integer><key>length</key><integer>1</integer><key>isNegative</key><true/><key>isCompact</key><true/><key>mantissa</key><array><integer>12345</integer><integer>0</integer><integer>0</integer><integer>0</integer><integer>0</integer><integer>0</integer><integer>0</integer><integer>0</integer></array></dict>" + "</array></plist>"
    do {
        let v = try PropertyListDecoder().decode([Decimal].self, from: Data(xml.utf8))
        r.record("decoded", v.map { $0.description })
    } catch {
        r.record("decoded", "threw")
    }
}
