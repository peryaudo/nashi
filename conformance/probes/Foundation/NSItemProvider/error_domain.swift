// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_error_domain(_ r: Recorder) {
    r.record("domain", NSItemProvider.errorDomain)
}
