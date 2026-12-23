// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_open_external_option_key_strings(_ r: Recorder) {
    r.record("universalLinksOnly", UIApplication.OpenExternalURLOptionsKey.universalLinksOnly.rawValue)
    r.record("eventAttribution", UIApplication.OpenExternalURLOptionsKey.eventAttribution.rawValue)
}
