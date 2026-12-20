// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_Store_configuration_identifier(_ r: Recorder) {
    let original = ModelConfiguration("identifier", isStoredInMemoryOnly: true, allowsSave: true)
    let identical = ModelConfiguration("identifier", isStoredInMemoryOnly: true, allowsSave: true)
    let renamed = ModelConfiguration("renamed", isStoredInMemoryOnly: true, allowsSave: true)
    let readOnly = ModelConfiguration("identifier", isStoredInMemoryOnly: true, allowsSave: false)
    let defaults = ModelConfiguration(isStoredInMemoryOnly: true)
    r.record("type", String(reflecting: type(of: original.id)))
    r.record("sameRead", original.id == original.id)
    r.record("equalConfigurations", [original == identical, original == renamed, original == readOnly])
    r.record("equalIdentifiers", [original.id == identical.id, original.id == renamed.id, original.id == readOnly.id])
    r.record("matchesName", [original, renamed, defaults].map { ($0.id as Any as? String) == $0.name })
}
