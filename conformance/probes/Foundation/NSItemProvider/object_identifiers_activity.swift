// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_object_identifiers_activity(_ r: Recorder) {
    let value = NSUserActivity(activityType: "com.example.a")
    r.record("identifiers", NSItemProvider(object: value).registeredTypeIdentifiers)
}
