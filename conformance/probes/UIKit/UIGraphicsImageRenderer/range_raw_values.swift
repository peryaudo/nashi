// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_range_raw_values(_ r: Recorder) {
    let cases: [UIGraphicsImageRendererFormat.Range] = [.unspecified, .automatic, .extended, .standard]
    r.record("cases", cases.map { $0.rawValue })
    r.record("accepted", ((-2...4).map { $0 } + [100]).map { UIGraphicsImageRendererFormat.Range(rawValue: $0)?.rawValue })
}
