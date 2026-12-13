// SPDX-License-Identifier: Apache-2.0
// Holdout: the first argument is that of the Swift command line.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_h_arguments_first(_ r: Recorder) {
    r.record("first_equal", ProcessInfo.processInfo.arguments.first == CommandLine.arguments.first)
}
