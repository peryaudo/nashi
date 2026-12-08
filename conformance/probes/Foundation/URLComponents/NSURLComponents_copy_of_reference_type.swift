// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_copy_of_reference_type(_ r: Recorder) {
    let c = URLComponents.ReferenceType()
    let copied = c.copy(with: nil)
    r.record("isReferenceType", copied is URLComponents.ReferenceType)
}
