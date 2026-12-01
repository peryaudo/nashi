// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_v1_key_values(_ r: Recorder) {
    r.record("NSLocalizedDescriptionKey", NSLocalizedDescriptionKey)
    r.record("NSLocalizedFailureReasonErrorKey", NSLocalizedFailureReasonErrorKey)
    r.record("NSLocalizedRecoverySuggestionErrorKey", NSLocalizedRecoverySuggestionErrorKey)
    r.record("NSLocalizedRecoveryOptionsErrorKey", NSLocalizedRecoveryOptionsErrorKey)
    r.record("NSRecoveryAttempterErrorKey", NSRecoveryAttempterErrorKey)
    r.record("NSHelpAnchorErrorKey", NSHelpAnchorErrorKey)
    r.record("NSLocalizedFailureErrorKey", NSLocalizedFailureErrorKey)
    r.record("NSDebugDescriptionErrorKey", NSDebugDescriptionErrorKey)
    r.record("NSUnderlyingErrorKey", NSUnderlyingErrorKey)
    r.record("NSMultipleUnderlyingErrorsKey", NSMultipleUnderlyingErrorsKey)
    r.record("NSStringEncodingErrorKey", NSStringEncodingErrorKey)
    r.record("NSURLErrorKey", NSURLErrorKey)
    r.record("NSFilePathErrorKey", NSFilePathErrorKey)
}
