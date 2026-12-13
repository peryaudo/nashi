// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_numbering_system_available(_ r: Recorder) {
    r.record("list", Locale.NumberingSystem.availableNumberingSystems.map { $0.identifier })
}
