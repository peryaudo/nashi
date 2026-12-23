// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_cedar_harbor_climbing(_ r: Recorder) {
    let styled = UIImage.SymbolConfiguration(textStyle: .callout, scale: .large)
    let pointed = UIImage.SymbolConfiguration(pointSize: 22, weight: .semibold)
    let result = styled.applying(pointed)
    r.record("values", [result == styled, result == pointed,
                        result == UIImage.SymbolConfiguration(pointSize: 22, weight: .semibold, scale: .large)])
    let back = pointed.applying(styled)
    r.record("back", [back == styled, back == pointed, back == UIImage.SymbolConfiguration(textStyle: .callout, scale: .large)])
}
