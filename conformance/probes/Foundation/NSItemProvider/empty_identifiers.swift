// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_empty_identifiers(_ r: Recorder) {
    r.record("identifiers", NSItemProvider().registeredTypeIdentifiers)
}
