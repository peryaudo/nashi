// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_SystemFont_monospaced_factory_equality(_ r: Recorder) {
    let font = UIFont.monospacedSystemFont(ofSize: 17, weight: .regular)
    r.record("itself", font == UIFont.monospacedSystemFont(ofSize: 17, weight: .regular))
    r.record("system", font == UIFont.systemFont(ofSize: 17, weight: .regular))
    r.record("monospacedDigit", font == UIFont.monospacedDigitSystemFont(ofSize: 17, weight: .regular))
    r.record("descriptorRoundTrip", font == UIFont(descriptor: font.fontDescriptor, size: 17))
}
