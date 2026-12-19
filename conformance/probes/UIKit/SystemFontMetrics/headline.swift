// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SystemFontMetrics_headline(_ r: Recorder) {
    let traits = UITraitCollection(preferredContentSizeCategory: .large)
    let font = UIFont.preferredFont(forTextStyle: .headline, compatibleWith: traits)
    let strings = [
        "Countries",
        "United States",
        "Population: 123,456,789",
        "WWW iii",
        "AV To office",
        "São Paulo"
    ]
    let sizes = strings.map { string in
        let size = (string as NSString).size(withAttributes: [.font: font])
        return [Double(size.width), Double(size.height)]
    }

    r.record("pointSize", Double(font.pointSize))
    r.record("ascender", Double(font.ascender))
    r.record("descender", Double(font.descender))
    r.record("lineHeight", Double(font.lineHeight))
    r.record("strings", strings)
    r.record("sizes", sizes)
}
