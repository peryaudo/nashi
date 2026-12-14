// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_string_constants(_ r: Recorder) {
    r.record("NSURLErrorDomain", NSURLErrorDomain)
    r.record("NSURLErrorFailingURLErrorKey", NSURLErrorFailingURLErrorKey)
    r.record("NSURLErrorFailingURLStringErrorKey", NSURLErrorFailingURLStringErrorKey)
    r.record("NSErrorFailingURLStringKey", NSErrorFailingURLStringKey)
    r.record("NSURLErrorFailingURLPeerTrustErrorKey", NSURLErrorFailingURLPeerTrustErrorKey)
    r.record("NSURLErrorBackgroundTaskCancelledReasonKey", NSURLErrorBackgroundTaskCancelledReasonKey)
    r.record("NSURLErrorNetworkUnavailableReasonKey", NSURLErrorNetworkUnavailableReasonKey)
}
