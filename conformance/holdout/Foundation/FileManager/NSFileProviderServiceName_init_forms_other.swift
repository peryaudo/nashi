// SPDX-License-Identifier: Apache-2.0
// U48: equivalence of the two initializer forms.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_NSFileProviderServiceName_init_forms_other(_ r: Recorder) {
    let name = NSFileProviderServiceName("service.example")
    let rawName = NSFileProviderServiceName(rawValue: "service.example")
    r.record("rawValue", name.rawValue)
    r.record("equal", name == rawName)
    r.record("sameHash", name.hashValue == rawName.hashValue)
}
