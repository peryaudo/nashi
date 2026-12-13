// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_NetworkServiceType_voip_vs_voice(_ r: Recorder) {
    r.record("equal", NSURLRequest.NetworkServiceType.voip == NSURLRequest.NetworkServiceType.voice)
    r.record("voip_raw", NSURLRequest.NetworkServiceType.voip.rawValue)
    r.record("voice_raw", NSURLRequest.NetworkServiceType.voice.rawValue)
}
