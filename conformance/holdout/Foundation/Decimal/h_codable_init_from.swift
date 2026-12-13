// SPDX-License-Identifier: Apache-2.0
// init(from:) of another property list dictionary.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_h_codable_init_from(_ r: Recorder) {
    let fields = "<key>exponent</key><integer>-5</integer><key>length</key><integer>2</integer><key>isNegative</key><false/><key>isCompact</key><false/>"
    let words = [1, 2, 0, 0, 0, 0, 0, 0].map { "<integer>\($0)</integer>" }.joined()
    let xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><array><dict>" + fields + "<key>mantissa</key><array>" + words + "</array></dict></array></plist>"
    do {
        let v = try PropertyListDecoder().decode([Decimal].self, from: Data(xml.utf8))
        r.record("decoded", v.map { $0.description })
    } catch {
        r.record("decoded", "threw")
    }
}
