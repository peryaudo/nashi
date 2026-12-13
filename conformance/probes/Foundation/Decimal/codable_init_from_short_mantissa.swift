// SPDX-License-Identifier: Apache-2.0
// init(from:) of a mantissa of one word (U10).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_codable_init_from_short_mantissa(_ r: Recorder) {
    let xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><array>" + "<dict><key>exponent</key><integer>3</integer><key>length</key><integer>1</integer><key>isNegative</key><false/><key>isCompact</key><true/><key>mantissa</key><array><integer>7</integer></array></dict>" + "</array></plist>"
    do {
        let v = try PropertyListDecoder().decode([Decimal].self, from: Data(xml.utf8))
        r.record("decoded", v.map { $0.description })
    } catch {
        r.record("decoded", "threw")
    }
}
