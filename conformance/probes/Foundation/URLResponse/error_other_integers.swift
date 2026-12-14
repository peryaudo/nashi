// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_other_integers(_ r: Recorder) {
    r.record("NSURLErrorCancelledReasonUserForceQuitApplication", NSURLErrorCancelledReasonUserForceQuitApplication)
    r.record("NSURLErrorCancelledReasonBackgroundUpdatesDisabled", NSURLErrorCancelledReasonBackgroundUpdatesDisabled)
    r.record("NSURLErrorCancelledReasonInsufficientSystemResources", NSURLErrorCancelledReasonInsufficientSystemResources)
    r.record("NSURLErrorFileOutsideSafeArea", NSURLErrorFileOutsideSafeArea)
}
