// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_appending_component_directoryHint(_ r: Recorder) {
    let reference: (URL) -> (Substring, URL.DirectoryHint) -> URL = URL.appending(component:directoryHint:)
    _ = reference
    r.record("compiled", true)
}
