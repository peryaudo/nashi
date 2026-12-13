// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLRequest through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLRequest_name(_ r: Recorder) {
    r.record("name", String(describing: URLRequest.self))
}
