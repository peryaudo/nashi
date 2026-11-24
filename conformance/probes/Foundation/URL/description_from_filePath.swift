// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_description_from_filePath(_ r: Recorder) {
    let u = URL(filePath: "/nashi/my file", directoryHint: .notDirectory)
    r.record("description", u.description)
    r.record("debugDescription", u.debugDescription)
}
