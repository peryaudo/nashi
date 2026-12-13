// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_available_identifiers(_ r: Recorder) {
    r.record("list", Locale.availableIdentifiers)
}
