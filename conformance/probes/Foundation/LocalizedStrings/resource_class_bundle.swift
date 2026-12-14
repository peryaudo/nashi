// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class SampleClass: NSObject {}

func probe_Foundation_LocalizedStrings_resource_class_bundle(_ r: Recorder) {
    let resource = LocalizedStringResource(
        "nashi.fixture.absent", defaultValue: "D", locale: Locale(identifier: "en"), bundle: .forClass(SampleClass.self))
    r.record("value", String(localized: resource))
}
