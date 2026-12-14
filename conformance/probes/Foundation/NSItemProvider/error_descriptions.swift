// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_error_descriptions(_ r: Recorder) {
    let cases: [NSItemProvider.ErrorCode] = [.unknownError, .itemUnavailableError, .unexpectedValueClassError, .unavailableCoercionError]
    r.record("descriptions", cases.map { NSError(domain: NSItemProvider.errorDomain, code: $0.rawValue).localizedDescription })
}
