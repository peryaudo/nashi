// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_unclaimed_opaque_links_are_queried(_ r: Recorder) {
    let links = ["zzz-unclaimed:payload", "zzz-unclaimed://host/path?q=1#top", "a+b.c-d:"]
    r.record("answers", links.map { UIApplication.shared.canOpenURL(URL(string: $0)!) })
}
