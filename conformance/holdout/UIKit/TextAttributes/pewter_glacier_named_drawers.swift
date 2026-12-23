// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_pewter_glacier_named_drawers(_ r: Recorder) {
    let pairs: [NSAttributedString.Key: String] = [
        .foregroundColor: "ink", .backgroundColor: "paper", .strokeColor: "rim",
        .link: "path", .accessibilitySpeechPitch: "tone", .languageIdentifier: "tongue",
    ]
    r.record("count", pairs.count)
    r.record("byName", Dictionary(uniqueKeysWithValues: pairs.map { ($0.key.rawValue, $0.value) }))
}
